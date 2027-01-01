function plot_T06_waveforms(out, show, part)
%PLOT_T06_WAVEFORMS  MATLAB graphs of the tests of topic 6, with numbered points.
%   plot_T06_waveforms            opens all graphs, saves them as .svg in Results_and_Reports/T06_figures
%   plot_T06_waveforms(out, 'off')  the same without windows, into the folder out
%   plot_T06_waveforms([], 'on', 'AB')  only the graphs of these tests (letters A to K); their points go to points_AB.json
%   Needs the files of test_T06_DC_DC_Conversion: T06_results.json and T06_waves/*.csv.
%   points.json holds time and value of every numbered point; the study guide prints its tables from it.
top = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Results_and_Reports');
if nargin < 1 || isempty(out), out = fullfile(top, 'T06_figures'); end
if nargin < 2, show = 'on'; end
if nargin < 3, part = 'ABCDEFGHIK'; end
if ~isfolder(out), mkdir(out); end
[Dc, Down, Tc2] = values();  Tc = 1e6/Dc.f_bb;                          % us, one switching cycle; Tc2: s, one cycle of the controller
r = jsondecode(fileread(fullfile(top, 'T06_results.json')));  wave = @(n) readtable(fullfile(top, 'T06_waves', [n '.csv']));
c = struct('vx', [.70 .15 .12], 'i', [.69 .46 0], 'bus', [.12 .37 .68], 'meas', [0 .52 .66], 'ok', [.15 .48 .24], 'en', [.42 .25 .63], 'ref', [.45 .50 .56], 'k1', [.80 .33 .10]);
F = [];  ax = [];  name = '';  logx = false;  pts = struct('fig', {}, 'no', {}, 't', {}, 'y', {}, 'unit', {}, 'sig', {});  todo = {};
avg = {'Color', c.ref, 'FontSize', 9, 'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'bottom'};  L = [-.2 1.3];
up = @(y, n) find(y(1:end-1) < max(y)/2 & y(2:end) >= max(y)/2, n) + 1;  first = @(k) k(1);              % rising edges of a gate signal

%% A: buck region
if any(part == 'A')
d = wave('A');  us = (d.t - d.t(first(up(d.v_gates_1, 1))))*1e6;
sheet('A1', 'Buck region, 24 V and 20 A: two cycles', [5 5 6 6 5]);
logic(1, us, {'Q1', 'Q2'}, [d.v_gates_1 d.v_gates_3]);  tr(2, us, d.v_SWA, c.bus, 'v_{SWA}', 'V', [-6 56], 0:24:48);  tr(3, us, [d.i_L1 d.i_ramp_1 d.i_cmd], [c.i; c.en; c.ref], 'Current', 'A', [-3 21], 0:5:20, {'i_{L1}', 'i_{L1} + slope', 'i_{cmd}'});  tr(4, us, [d.i_L1 d.i_L2 d.i_L1+d.i_L2], [c.i; c.k1; c.ok], 'Current', 'A', [4 23], 5:5:20, {'i_{L1}', 'i_{L2}', 'both together'});  tr(5, us, 1e3*(d.v_out - 24), c.meas, 'v_{out} - 24 V', 'mV', [-9 1], -8:4:0);
k = at(us, 2);  pt(2, us(k), d.v_SWA(k), 'V', 'v_SWA', 30, -16);  k = top_of(d.i_L1, us, 0, Tc);  pt(3, us(k), d.i_L1(k), 'A', 'i_L1', 34, 22);  k = low_of(d.i_L1, us, 1, Tc + .2);  pt(3, us(k), d.i_L1(k), 'A', 'i_L1', 34, -4);  k = top_of(d.i_L2, us, 0, Tc);  pt(4, us(k), d.i_L2(k), 'A', 'i_L2', 24, 12);  k = at(us, 6);  pt(4, us(k), d.i_L1(k) + d.i_L2(k), 'A', 'i_sum', 30, -18);
done([-1 13], 0:1:13, 'Time from the moment when Q1 turns on (µs)', {0 't0'; Tc 't0 + T'});

d = wave('A_rc1');  e = wave('A_rc2');  us = (d.t - d.t(1))*1e6;
sheet('A2', 'Output of 12 V: the same choke ripple with one phase and with two', [6 6 7]);
tr(1, us, d.i_L1 + d.i_L2, c.vx, 'Current', 'A', [6 14], 6:2:14, {'one phase: the whole current in L1 (one choke only)'});  tr(2, us, [e.i_L1 e.i_L2], [c.i; c.k1], 'Current', 'A', [1 9], 2:2:8, {'two phases: i_{L1}', 'i_{L2}, half a cycle later'});  tr(3, us, [d.i_L1+d.i_L2-mean(d.i_L1+d.i_L2), e.i_L1+e.i_L2-mean(e.i_L1+e.i_L2)], [c.vx; c.ok], 'Ripple', 'A', [-3.2 3.2], -3:1:3, {'one phase', 'sum of two phases'});
y = d.i_L1 + d.i_L2;  k = top_of(y, us, 2, 2 + Tc);  pt(1, us(k), y(k), 'A', 'i_L1', 30, 4);  k = top_of(e.i_L1, us, 2, 2 + Tc);  pt(2, us(k), e.i_L1(k), 'A', 'i_L1', 30, 6);  y = e.i_L1 + e.i_L2 - mean(e.i_L1 + e.i_L2);  k = top_of(y, us, 2, 2 + Tc/2);  pt(3, us(k), y(k), 'A', 'ripple', 30, 18);
done([0 16], 0:2:16, 'Time (µs)', {});

d = wave('A_30');  us = (d.t - d.t(1))*1e6;  y = d.i_in - d.i_Cin;
sheet('A3', 'Input of the buck stage at 30 V and 20 A', [6 6 6]);
tr(1, us, y, c.vx, 'i_{Q1}+i_{Q1b}', 'A', [-5 27], 0:10:20);  tr(2, us, d.i_Cin, c.i, 'i_{CIN}', 'A', [-4.5 4.5], -3:3:3);  tr(3, us, d.i_in, c.ok, 'i_{in}', 'A', [-5 27], 0:10:20);
k = top_of(y, us, 3, 3 + Tc/2);  pt(1, us(k), y(k), 'A', 'i_Q', 24, 8);  k = at(us, us(k) + .45*Tc - 1.2);  pt(1, us(k), y(k), 'A', 'i_Q', 24, -20);  k = low_of(d.i_Cin, us, 3, 3 + Tc/2);  pt(2, us(k), d.i_Cin(k), 'A', 'i_CIN', 30, -2);  k = at(us, 6.4);  pt(3, us(k), d.i_in(k), 'A', 'i_in', 30, 22);
done([0 16], 0:2:16, 'Time (µs)', {});
end

%% B: boost region
if any(part == 'B')
d = wave('B');  us = (d.t - d.t(first(up(d.v_gates_5, 1))))*1e6;
sheet('B1', 'Boost region, 60 V and 10 A: two cycles', [5 5 6 6 6]);
logic(1, us, {'Q3', 'Q4'}, [d.v_gates_5 d.v_gates_7]);  tr(2, us, d.v_SWB, c.bus, 'v_{SWB}', 'V', [-7 72], 0:30:60);  tr(3, us, [d.i_L1 d.i_L2], [c.i; c.k1], 'Current', 'A', [2 11], 2:2:10, {'i_{L1}', 'i_{L2}'});  tr(4, us, [d.i_Q4 d.i_Cout], [c.vx; c.en], 'Current', 'A', [-8 12], -5:5:10, {'i_{Q4}', 'i_{COUT}'});  tr(5, us, 1e3*(d.v_out - mean(d.v_out)), c.meas, 'v_{out} ripple', 'mV', [-36 36], -30:15:30);
k = at(us, 3.4);  pt(2, us(k), d.v_SWB(k), 'V', 'v_SWB', 10, -18);  k = top_of(d.i_L1, us, 0, Tc);  pt(3, us(k), d.i_L1(k), 'A', 'i_L1', 30, 4);  k = top_of(d.i_Q4, us, 0, Tc);  pt(4, us(k), d.i_Q4(k), 'A', 'i_Q4', 30, 2);  k = low_of(d.i_Cout, us, 0, 2);  pt(4, us(k), d.i_Cout(k), 'A', 'i_COUT', 34, -4);  y = 1e3*(d.v_out - mean(d.v_out));  k = top_of(y, us, 0, Tc/2);  pt(5, us(k), y(k), 'mV', 'v_out', 30, 2);
done([-1 13], 0:1:13, 'Time from the moment when Q3 turns on (µs)', {0 't0'; Tc 't0 + T'});

d = wave('B_rhp');  e = wave('B_rhpL');
sheet('B2', 'Right-half-plane zero: the duty cycle goes up, and the output current first goes down', [8 8]);
tr(1, d.t_us, d.i_avg, c.vx, 'Current to C\_OUT', 'A', [-.9 2.2], -.5:.5:2);  yline(ax(1), 0, '-', 'Color', c.ref, 'HandleVisibility', 'off');  tr(2, e.t_us, e.i_L1, c.i, 'i_{L1}', 'A', [4.9 7.4], 5:.5:7);
[~, k] = min(d.i_avg + 9*(d.t_us < 0 | d.t_us > 40));  pt(1, d.t_us(k), d.i_avg(k), 'A', 'i_COUT', 36, -6);  k = find(d.i_avg > 0 & d.t_us > d.t_us(k), 1);  pt(1, d.t_us(k), d.i_avg(k), 'A', 'i_COUT', 40, -12);  k = at(d.t_us, 80);  pt(1, d.t_us(k), d.i_avg(k), 'A', 'i_COUT', -30, 20);  k = at(e.t_us, 60);  pt(2, e.t_us(k), e.i_L1(k), 'A', 'i_L1', 30, -22);
done([-40 110], -40:10:110, 'Time from the step of the ratio m (µs), average of one cycle, test choke 150 µH', {0 't0'});
end

%% C: three regions
if any(part == 'C')
d = wave('C');  ms = d.t*1e3;
sheet('C1', 'The set point runs from 40 V to 56 V, through all three regions', [8 7 5 7]);
tr(1, ms, [d.v_out d.V_ref d.v_48], [c.vx; c.ref; c.bus], 'Voltage', 'V', [38 60], 40:4:56, {'v_{out}', 'V_{ref}', 'v_{48}, input'});  tr(2, ms, [d.d_A d.d_B], [c.bus; c.vx], 'Duty cycle', '', [-.05 1.12], 0:.25:1, {'d_A, leg A', 'd_B, leg B'});  logic(3, ms, {'near 48 V', 'boost region'}, [d.x_near d.boost]);  tr(4, ms, d.i_L1, c.i, 'i_{L1}', 'A', [1 13], 2:2:12);
k = find(d.x_near > .01, 1);  pt(1, ms(k), d.v_out(k), 'V', 'v_out', -20, 32);  pt(2, ms(k) + .02, d.d_A(k + 8), '', 'd_A', 36, -16);  k = find(d.boost > .5, 1);  pt(1, ms(k), d.v_out(k), 'V', 'v_out', 30, -22);  k = find(d.x_near > .01, 1, 'last');  pt(1, ms(k), d.v_out(k), 'V', 'v_out', 30, -22);  k = at(ms, 5);  pt(2, ms(k), d.d_B(k), '', 'd_B', 10, 24);
done([0 5.2], 0:.5:5, 'Time (ms)', {});

d = wave('C_48_1');  e = wave('C_48_2');  us = (d.t - d.t(1))*1e6;
sheet('C2', '48 V from 48 V: three regions against a classical buck-boost', [5 5 5 5 8]);
tr(1, us, d.v_SWA, c.bus, 'v_{SWA}', 'V', [-8 58], 0:24:48, {'three regions: each leg switches only for a short time'});  tr(2, us, d.v_SWB, c.vx, 'v_{SWB}', 'V', [-8 58], 0:24:48);  tr(3, us, e.v_SWA, c.bus, 'v_{SWA}', 'V', [-8 58], 0:24:48, {'classical buck-boost: both legs with half a cycle'});  tr(4, us, e.v_SWB, c.vx, 'v_{SWB}', 'V', [-8 58], 0:24:48);  tr(5, us, [d.i_L1 e.i_L1], [c.ok; c.vx], 'i_{L1}', 'A', [3 21], 5:5:20, {'three regions', 'classical buck-boost'});
k = top_of(d.i_L1, us, 2, 2 + Tc);  pt(5, us(k), d.i_L1(k), 'A', 'i_L1', 24, 18);  k = top_of(e.i_L1, us, 2, 2 + Tc);  pt(5, us(k), e.i_L1(k), 'A', 'i_L1', 24, 0);  k = low_of(e.i_L1, us, 2, 2 + Tc);  pt(5, us(k), e.i_L1(k), 'A', 'i_L1', 30, -2);
done([0 16], 0:2:16, 'Time (µs)', {});
end

%% D: dead time, sharing
if any(part == 'D')
d = wave('D_dead');  q = find(d.v_gates_1(1:end-1) > 6 & d.v_gates_1(2:end) <= 6, 1) + 1;  x = 1e9*(d.t - d.t(q));  hold_ = @(y) reshape([y(1:end-1) y(1:end-1)]', [], 1);  xh = reshape([x(1:end-1) x(2:end)]', [], 1);      % every solver step holds its value until the next one
sheet('D1', 'Dead time: Q1 turns off, 57.7 ns later Q2 turns on', [5 7]);
logic(1, xh, {'Q1', 'Q2'}, [hold_(d.v_gates_1) hold_(d.v_gates_3)]);  tr(2, xh, hold_(d.v_SWA), c.bus, 'v_{SWA}', 'V', [-6 54], 0:12:48);
k = at(xh, 30);  v = hold_(d.v_SWA);  pt(2, xh(k), v(k), 'V', 'v_SWA', 20, 34);  k = at(xh, 125);  pt(2, xh(k), v(k), 'V', 'v_SWA', 20, 34);
done([-100 200], -100:20:200, 'Time from the moment when Q1 turns off (ns)', {0 't0'; 1e9*Dc.t_dead 't0 + 57.7 ns'});

d = wave('D_sync1');  e = wave('D_sync0');  us = (d.t - d.t(first(up(d.v_gates_1, 1))))*1e6;  u2 = (e.t - e.t(first(up(e.v_gates_1, 1))))*1e6;
sheet('D2', 'Q2 as a switch against its body diode: voltage of the switch node near ground', [7 7]);
tr(1, us, 1e3*d.v_SWA, c.ok, 'v_{SWA}', 'mV', [-1000 200], -900:300:0, {'Q2 works as a synchronous rectifier'});  tr(2, u2, 1e3*e.v_SWA, c.vx, 'v_{SWA}', 'mV', [-1000 200], -900:300:0, {'only the body diode of Q2'});
k = at(us, 5.2);  pt(1, us(k), 1e3*d.v_SWA(k), 'mV', 'v_SWA', 10, -24);  k = low_of(d.v_SWA, us, 3, 5);  pt(1, us(k), 1e3*d.v_SWA(k), 'mV', 'v_SWA', 30, 4);  k = at(u2, 5.2);  pt(2, u2(k), 1e3*e.v_SWA(k), 'mV', 'v_SWA', 10, 24);
done([0 13], 0:1:13, 'Time from the moment when Q1 turns on (µs)', {});

d = wave('D_1');  e = wave('D_2');
sheet('D3', 'Phase 2 is on for 0.5 percent less: how do the phases share the current?', [8 8]);
tr(1, 1e3*d.t, [d.i_1 d.i_2], [c.i; c.k1], 'Voltage mode', 'A', [5 15], 6:2:14, {'i_{L1}', 'i_{L2}'});  tr(2, 1e3*e.t, [e.i_1 e.i_2], [c.i; c.k1], 'Current mode', 'A', [5 15], 6:2:14, {'i_{L1}', 'i_{L2}'});
k = at(1e3*d.t, 3.5);  pt(1, 1e3*d.t(k), d.i_1(k), 'A', 'i_L1', 24, -22);  pt(1, 1e3*d.t(k), d.i_2(k), 'A', 'i_L2', 24, 22);  k = numel(e.t) - 20;  pt(2, 1e3*e.t(k), e.i_1(k), 'A', 'i_L1', 30, 22);
done([0 4.2], 0:.5:4, 'Time (ms), average of one cycle', {});
end

%% E: battery converter
if any(part == 'E')
d = wave('E');  us = (d.t - d.t(1))*1e6;  k0 = low_of(d.triangle, us, 3, 3 + Tc);  us = us - us(k0);
sheet('E1', 'Charging with 4 A: leg A stays on, leg B switches around the middle of the cycle', [7 5 6 6]);
tr(1, us, [d.triangle d.d_Ab d.share_Q8], [c.ref; c.bus; c.vx], 'Carrier', '', [-.05 1.15], 0:.25:1, {'triangle', 'd_A', 'q_B'});  tr(2, us, d.v_SWC, c.bus, 'v_{SWC}', 'V', [-6 58], 0:24:48);  tr(3, us, d.i_Lb, c.i, 'i_{LB}', 'A', [2.5 6.5], 3:1:6);  tr(4, us, d.i_pk, c.ok, 'i_{PK}', 'A', [3 5], 3:.5:5);
k = top_of(d.i_Lb, us, 0, Tc);  pt(3, us(k), d.i_Lb(k), 'A', 'i_LB', 30, 4);  k = at(us, 0);  pt(3, us(k), d.i_Lb(k), 'A', 'i_LB', 24, 20);  k = at(us, 2);  pt(4, us(k), d.i_pk(k), 'A', 'i_PK', 10, 24);
done([-3 9], -3:1:9, 'Time from the lowest point of the triangle (µs)', {0 't0'; Tc/2 't0 + T/2'});

d = wave('E_ups');  ms = d.t*1e3;
sheet('E2', 'The mains fails at full bench power: the battery takes over, without an order', [7 8 8 6]);
tr(1, ms, d.v_48, c.bus, 'v_{48}', 'V', [45.2 48.6], 45:1:48);  yline(ax(1), Dc.V_ups, '--', '46 V', avg{:});  tr(2, ms, [d.i_ref d.u_bus d.i_power], [c.ref; c.en; c.ok], 'Wishes', 'A', [-26 16], -20:10:10, {'i_{ref}, chosen', 'u_{bus}, hold the bus', 'i_{power}, power that is left'});  tr(3, ms, d.i_Lb, c.i, 'i_{LB}', 'A', [-26 12], -20:10:10);  tr(4, ms, d.v_out, c.vx, 'v_{out}', 'V', [59.6 60.4], 59.6:.2:60.4);
[~, k] = min(d.v_48);  pt(1, ms(k), d.v_48(k), 'V', 'v_48', 10, 30);  k = at(ms, 4);  pt(1, ms(k), d.v_48(k), 'V', 'v_48', 10, 30);  k = at(ms, 4);  pt(2, ms(k), d.u_bus(k), 'A', 'u_bus', 10, 26);  i_ = movmean(d.i_Lb, 25);  for q = [1.6 4 5.8], k = at(ms, q);  pt(3, ms(k), i_(k), 'A', 'i_LB', 14, 26 - 52*(q ~= 4)); end
done([1 6.5], 1:.5:6.5, 'Time (ms)', {2 'mains off'; 4.5 'mains back'});
end

%% F: load step
if any(part == 'F')
d = wave('F_c');  e = wave('F_v');  us = (d.t - .8e-3)*1e6;
sheet('F1', 'Load step from 10 A to 20 A at 24 V', [5 9 8]);
tr(1, us, d.i_load, c.i, 'i_{out}', 'A', [8 23], 10:5:20);  tr(2, us, [d.v_out e.v_out], [c.bus; c.vx], 'v_{out}', 'V', [23.1 24.4], 23.2:.2:24.4, {'current mode', 'voltage mode'});  tr(3, us, [d.i_L1 e.i_L1], [c.bus; c.vx], 'i_{L1}', 'A', [0 18], 0:5:15, {'current mode', 'voltage mode'});
[~, k] = min(d.v_out + 99*(us < 0));  pt(2, us(k), d.v_out(k), 'V', 'v_out', 50, -12);  [~, k] = min(e.v_out + 99*(us < 0));  pt(2, us(k), e.v_out(k), 'V', 'v_out', -26, -24);  k = top_of(d.i_L1, us, 0, 1000);  pt(3, us(k), d.i_L1(k), 'A', 'i_L1', 50, 8);  k = top_of(e.i_L1, us, 0, 1000);  pt(3, us(k), e.i_L1(k), 'A', 'i_L1', 50, 4);
done([-100 1000], -100:100:1000, 'Time from the load step (µs)', {0 't1'});
end

%% G: slope compensation, loop gain
if any(part == 'G')
d = wave('G_1');  e = wave('G_2');  us = d.t*1e6;
sheet('G1', 'A disturbance at 36 V: 1 A with slope compensation, 0.3 A without it', [8 8]);
tr(1, us, [d.i_L1 d.i_ramp_1 d.i_cmd], [c.i; c.en; c.ref], 'With slope', 'A', [-2 10], 0:2:10, {'i_{L1}', 'i_{L1} + slope', 'i_{cmd}'});  tr(2, us, [e.i_L1 e.i_cmd], [c.vx; c.ref], 'Without slope', 'A', [-4 10], -2:2:10, {'i_{L1}', 'i_{cmd}'});
v = interp1(us, d.i_L1, (0:3)*Tc + .04);  pt(1, .04, v(1), 'A', 'i_L1', 40, -14);  pt(1, Tc + .04, v(2), 'A', 'i_L1', 40, -14);  pt(1, 2*Tc + .04, v(3), 'A', 'i_L1', 40, -14);  v = interp1(us, e.i_L1, (0:4)*Tc + .04);  for j = 1:3, pt(2, (j-1)*Tc + .04, v(j), 'A', 'i_L1', 40, -16); end,  pt(2, 3*Tc + .04, v(4), 'A', 'i_L1', 44, 4);
done([0 8*Tc], 0:5:60, 'Time (µs)', {});

d = wave('G_late1');  e = wave('G_late2');  us = (d.t - d.t(1))*1e6;
sheet('G2', 'The same two cases half a millisecond later', [8 8]);
tr(1, us, d.v_SWA, c.ok, 'v_{SWA}', 'V', [-6 58], 0:12:48, {'with slope compensation: every pulse has the same length'});  tr(2, us, e.v_SWA, c.vx, 'v_{SWA}', 'V', [-6 58], 0:12:48, {'without: long and short pulses, the output ripple is larger and the choke can be heard'});
done([0 46], 0:5:45, 'Time (µs)', {});

f = logspace(2, 4.5, 400)';  s = 1j*2*pi*f;  LL = loop(s, 1);  LL(:, 2) = loop(s, 4);
sheet('J1', 'Loop gain of the bench stage, current mode: lines = by hand, circles = model', [9 9]);  logx = true;
tr(1, f, 20*log10(abs(LL)), [c.bus; c.vx], 'Gain', 'dB', [-35 45], -30:15:45, {'24 V, 20 A', '60 V, 10 A'});  tr(2, f, unwrap(angle(LL))*180/pi, [c.bus; c.vx], 'Phase', '°', [-270 -60], -270:45:-90);  yline(ax(1), 0, '-', 'Color', c.ref, 'HandleVisibility', 'off');  yline(ax(2), -180, '--', 'no margin left', avg{:});
fm = [r.g.f];  gm = 20*log10([r.g.g]);  pm = [r.g.p] - 180;  plot(ax(1), fm, gm, 'o', 'Color', c.bus, 'MarkerSize', 8, 'LineWidth', 1.8, 'HandleVisibility', 'off');  plot(ax(2), fm, pm, 'o', 'Color', c.bus, 'MarkerSize', 8, 'LineWidth', 1.8, 'HandleVisibility', 'off');
pt(1, fm(1), gm(1), 'dB', 'gain', 40, 18);  pt(1, fm(2), gm(2), 'dB', 'gain', 40, 24);  pt(1, fm(3), gm(3), 'dB', 'gain', 40, 18);  pt(2, fm(2), pm(2), '°', 'phase', 40, 18);
done([100 30000], [100 200 500 1000 2000 5000 10000 20000], 'Frequency (Hz)', {});
end

%% H: charging
if any(part == 'H')
d = wave('H_mean');  e = wave('H');
sheet('H1', 'End of the charge: constant current, then constant voltage (4000 times faster than in reality)', [8 8 4 6]);
tr(1, d.t_ms, d.v, c.bus, 'v_{PK}', 'V', [55 55.3], 55:.1:55.3);  yline(ax(1), Dc.V_cv, '--', '55.2 V', avg{:}, 'LabelHorizontalAlignment', 'left');  tr(2, d.t_ms, d.i, c.i, 'i_{PK}', 'A', [-.5 5], 0:1:5);  logic(3, 1e3*e.t, {'FULL'}, e.FULL);  tr(4, 1e3*e.t, 100*e.soc, c.ok, 'Charge', '%', [98.1 98.5], 98.1:.1:98.5);
k = at(d.t_ms, 1e3*r.H.t_cv);  pt(1, d.t_ms(k), d.v(k), 'V', 'v_PK', 40, -24);  k = at(d.t_ms, 2.5);  pt(2, d.t_ms(k), d.i(k), 'A', 'i_PK', 20, -26);  k = at(d.t_ms, 1e3*(r.H.t_full - Dc.t_full));  pt(2, d.t_ms(k), d.i(k), 'A', 'i_PK', 24, 24);  k = at(d.t_ms, 1e3*r.H.t_full);  pt(3, d.t_ms(k), .7, '', 'FULL', 24, -6);  pts(end).y = 1;  
done([0 11.5], 0:1:11, 'Time of the simulation (ms)', {});

d = wave('E_ups');  e = wave('H_bad');  us = (d.t - 2e-3)*1e6;  u2 = (e.t - .6e-3)*1e6;
sheet('H2', 'Mains failure: loops that follow against loops that stay at their limit', [8 8 8]);
tr(1, us, d.v_48, c.ok, 'v_{48}', 'V', [32 50], 35:5:50, {'the waiting loops follow'});  plot(ax(1), u2, e.v_48, 'Color', c.vx, 'LineWidth', 1.5, 'DisplayName', 'they do not follow');  ax(1).UserData = true;  title(ax(1), '');  plot(ax(1), nan, nan);  yline(ax(1), Dc.V_ilo, '--', '40 V, outputs stop', avg{:}, 'LabelHorizontalAlignment', 'left');
tr(2, us, [d.u_bus d.i_ref], [c.en; c.ref], 'Loops follow', 'A', [-30 30], -20:10:20, {'u_{bus}', 'i_{ref}'});  tr(3, u2, [min(e.u_bus, 200) e.i_ref], [c.en; c.ref], 'They do not', 'A', [-40 230], 0:100:200, {'u_{bus}', 'i_{ref}'});
set(findobj(ax(1), 'Type', 'line', 'DisplayName', 'the waiting loops follow'), 'DisplayName', 'the waiting loops follow');
[~, k] = min(d.v_48);  pt(1, us(k), d.v_48(k), 'V', 'v_48', 20, 20);  k = at(u2, 1e6*r.h.t_pg);  pt(1, u2(k), e.v_48(k), 'V', 'v_48', -20, -28);  k = at(u2, 5);  pt(3, u2(k), min(e.u_bus(k), 200), 'A', 'u_bus', 40, -20);
done([-100 1400], 0:200:1400, 'Time from the mains failure (µs)', {0 't0'});
end

%% I: short circuit, overvoltage
if any(part == 'I')
d = wave('I');  us = (d.t - .6e-3)*1e6;
sheet('I1', 'Short circuit at the bench output, 24 V: limit in every cycle, no trip', [6 8 6 4]);
tr(1, us, d.v_out, c.bus, 'v_{out}', 'V', [-2 28], 0:8:24);  tr(2, us, [d.i_L1 d.i_cmd], [c.i; c.ref], 'Current', 'A', [0 25], 0:5:20, {'i_{L1}', 'i_{cmd}'});  yline(ax(2), Dc.I_trip, '--', '22 A, trip', avg{:}, 'HandleVisibility', 'off');  tr(3, us, d.v_48, c.meas, 'v_{48}', 'V', [47.2 48.8], 47.2:.4:48.8);  logic(4, us, {'OUT\_OK'}, d.OUT_OK);
k = at(us, 3);  pt(1, us(k), d.v_out(k), 'V', 'v_out', 40, 20);  k = at(us, 800);  pt(1, us(k), d.v_out(k), 'V', 'v_out', 10, 30);  k = top_of(d.i_L1, us, 0, 1000);  pt(2, us(k), d.i_L1(k), 'A', 'i_L1', 30, -26);
done([-50 1000], 0:100:1000, 'Time from the short circuit (µs)', {0 't1'});

d = wave('I_ov');  us = (d.t - r.i.t)*1e6;
sheet('I2', 'The output divider reports only 80 percent: the overvoltage trip stops both converters', [8 7 4 4]);
tr(1, us, [d.v_out d.v_om], [c.vx; c.ref], 'Voltage', 'V', [38 66], 40:5:65, {'v_{out}, real', 'what the controller sees'});  yline(ax(1), Dc.V_bbov, '--', '63 V, trip', avg{:});  tr(2, us, [d.i_L1 d.i_Lb], [c.i; c.ok], 'Current', 'A', [-7 21], -5:5:20, {'i_{L1}, bench', 'i_{LB}, battery'});  tr(3, us, d.v_gates_1, c.en, 'Q1', '', L, [0 1]);  tr(4, us, d.TRIP_DC, c.vx, 'TRIP\_DC', '', L, [0 1]);
k = at(us, 0);  pt(1, us(k), d.v_out(k), 'V', 'v_out', -60, -30);  k = at(us, -30);  pt(1, us(k), d.v_om(k), 'V', 'v_om', -24, -24);  k = top_of(d.i_L1, us, -300, -250);  pt(2, us(k), d.i_L1(k), 'A', 'i_L1', 30, -4);  k = at(us, 60);  pt(2, us(k), d.i_Lb(k), 'A', 'i_LB', 20, 24);  k = find(d.TRIP_DC > .5, 1);  pt(4, us(k), 1, '', 'TRIP_DC', 24, -10);
done([-400 200], -400:50:200, 'Time from the trip (µs)', {0 't0'});
end

%% K, J: start and pack switch
if any(part == 'K')
d = wave('K');  ms = 1e3*d.t;
sheet('K1', 'Cold start to 24 V with a load of 2.4 ohm', [8 7 5 4]);
tr(1, ms, [d.v_out d.V_ref], [c.bus; c.ref], 'Voltage', 'V', [-2 28], 0:6:24, {'v_{out}', 'V_{ref}'});  tr(2, ms, [d.i_L1 d.i_cmd], [c.i; c.ref], 'Current', 'A', [-1 13], 0:3:12, {'i_{L1}', 'i_{cmd}'});  tr(3, ms, d.m, c.en, 'm', '', [-.05 .65], 0:.2:.6);  logic(4, ms, {'OUT\_OK'}, d.OUT_OK);
k = at(ms, 1e3*r.K.t_90);  pt(1, ms(k), d.v_out(k), 'V', 'v_out', 40, -22);  k = top_of(d.v_out, ms, 3, 6);  pt(1, ms(k), d.v_out(k), 'V', 'v_out', 40, 14);  k = top_of(d.i_L1, ms, 0, 6);  pt(2, ms(k), d.i_L1(k), 'A', 'i_L1', 40, 8);
done([0 6], 0:.5:6, 'Time (ms)', {});

d = wave('J');  us = 1e6*d.t - 1000;
sheet('K2', 'The pack switch opens while charging: the voltage loop takes over', [8 7 7]);
tr(1, us, d.v_pk, c.bus, 'v_{PK}', 'V', [52.4 56.2], 53:1:56);  yline(ax(1), Dc.V_cv, '--', '55.2 V', avg{:}, 'LabelHorizontalAlignment', 'left');  tr(2, us, [d.i_Lb d.i_pk], [c.i; c.ok], 'Current', 'A', [-3 8], -2:2:8, {'i_{LB}', 'i_{PK}'});  tr(3, us, [max(min(d.u_cv, 12), -6) d.i_ref], [c.en; c.ref], 'Wishes', 'A', [-7 13], -5:5:10, {'u_{cv}', 'i_{ref}, chosen'});
k = top_of(d.v_pk, us, 0, 3000);  pt(1, us(k), d.v_pk(k), 'V', 'v_PK', 40, 8);  k = at(us, 2500);  pt(1, us(k), d.v_pk(k), 'V', 'v_PK', 10, -30);  k = find(d.cv_now > .5 & us > 0, 1);  pt(3, us(k), d.i_ref(k), 'A', 'i_ref', 40, 16);
done([-200 3000], 0:500:3000, 'Time from the opening of the switch (µs)', {0 't1'});
end

pf = 'points';  if nargin > 2, pf = [pf '_' part]; end
fid = fopen(fullfile(out, [pf '.json']), 'w');  fwrite(fid, jsonencode(pts));  fclose(fid);  fprintf('%d points\n', numel(pts));

    function k = top_of(y, t, a, b),  k = find(t >= a & t <= b);  [~, j_] = max(y(k));  k = k(j_);  end
    function k = low_of(y, t, a, b),  k = top_of(-y, t, a, b);  end

    function k = at(t, x),  [~, k] = min(abs(t - x));  end

    function G = loop(s, k)                                        % loop gain by hand, the same formula as in dc_loop.m
        Vo = Dc.V_pt(k);  q = 1 - Dc.dB(k);  f_ = Dc.f_bb;  e1 = exp(-s*1.5*Tc2)./(1 + s*Dc.tau_o);
        if Dc.u_pt(k), m1 = Dc.V_i/Dc.L;  Dd = Dc.dB(k);  g_ = 0; else, m1 = (Dc.V_i - Vo)/Dc.L;  Dd = Dc.dA(k);  g_ = Dc.S_a/Dc.V_i*(1 - e1) + (1 - 2*Dd)/(2*Dc.L*f_); end
        Q = 1/(pi*max((1 + Dc.m_a/m1)*(1 - Dd) - 0.5, 0.05));  wn = pi*f_;  Zo = 1./(1/Dc.R_pt(k) + 1./(1./(s*Dc.C_out) + Dc.ESR_o) + Dc.N_ph*q*g_);
        G = (Dc.K_p + Dc.K_i./s).*Dc.N_ph*q.*(1 - s*Dc.L_e(k)/Dc.R_pt(k)*(Dc.m_pt(k) >= 1)).*Zo./(1 + s/(wn*Q) + (s/wn).^2).*e1;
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
        drawnow;  exportgraphics(F, fullfile(out, [name '.svg']), 'ContentType', 'vector');  exportgraphics(F, fullfile(tempdir, ['T06_' name '.png']), 'Resolution', 80);
        if strcmp(show, 'off'), close(F); end
    end
end

function X = right(a, x, part)                                          % x moved to the right by a part of the axis
if strcmp(a.XScale, 'log'), X = x*(a.XLim(2)/a.XLim(1))^part; else, X = x + part*diff(a.XLim); end
end

function [D, W, T] = values(),  init_DC_DC_Conversion;  D = Dc;  W = Down;  T = SimCtrl.Ts_ctrl;  end
