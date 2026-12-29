%HBPS_S0_RUN_TESTS  Section 0: test the sequencing, the battery switch-over and the fault lockout.
%   Open this file in MATLAB and press Run. No toolbox is needed.
%   The power stages are average equations (energy balance), not switching circuits.
%   Results: the table in the Command Window, results.json and the csv files in traces/.

here = fileparts(mfilename('fullpath'));  if isempty(here), here = pwd; end
addpath(here);
T = readtable(fullfile(here, '..', '..', '..', '00_Project_Management', 'HBPS_Parameter_Register.csv'), 'TextType', 'string');
p = struct();  for k = 1:height(T), p.(T.symbol(k)) = double(T.value(k)); end
p.P_load = p.P_bench/p.eta_bench + (2*p.V_ana*p.I_ana + p.V_log*p.I_log)/p.eta_aux + p.P_pd/p.eta_pd;
fprintf('Full load on the 48 V bus: %.1f W\n', p.P_load);
if ~isfolder(fullfile(here, 'traces')), mkdir(fullfile(here, 'traces')); end
R = {};  num = struct();

%% A. How often does the supervisor run? Four ways to count 65 fast cycles, one second each
n = (1:p.f_sw)';
num.sup_modulo = sum(mod(n, p.N_outer) == 0 & mod(n, p.N_sup) == 0);
c = 0; a = 0; d = 0; b = 0; e = 0; f = 0;
for k = 1:p.f_sw
    c = c + 1;  if mod(k, p.N_outer) == 0 && c == p.N_sup, c = 0; a = a + 1; end
    d = d + 1;  if mod(k, p.N_outer) == 0 && d >= p.N_sup, d = 0; b = b + 1; end
    e = e + 1;  if e == p.N_sup, e = 0; f = f + 1; end
end
num.sup_equal = a;  num.sup_atleast = b;  num.sup_own = f;
R = add(R, 'Supervisor with its own counter runs 1000 times per second', f == 1000, sprintf('%d', f));

%% B. Scenarios. Each row: time in s, name of the thing that changes, new value
z = @(varargin) reshape(varargin, 3, [])';
base = struct('ac', 1, 'batt', 1, 'load', 1, 'pack', p.Vpack_rest, 'regen', 0, 'hold', true);

% 1 Cold start on mains, then a mains failure, then the mains returns
q = sim_one(p, base, z(1.5,'ac',0, 2.5,'ac',1), 6.0);  save_trace(here, 'grid_loss_return', q, 1.4, 5.6);
save_trace(here, 'cold_start', q, 0, 0.9);  save_fast(here, 'transfer', q);
w = q.t > 0.9;
num.t_start = q.t(find(q.out, 1));  num.t_loss_to_ups = q.t_ups - 1.5;  num.t_hw = q.t_hw;
num.v48_min = min([q.v48(w); q.fast(:,2)]);  num.i_pack_peak = q.i_pack_peak;  num.v400_min_return = min(q.v400(q.t > 4 & q.t < 6));
num.t_return = q.t(find(q.t > 1.6 & q.mode == 3, 1)) - 2.5;  num.v48_ups = q.v48(find(q.t > 2.4, 1));
num.v400_max = max(q.v400);  num.v48_min_return = min(q.v48(q.t > 4 & q.t < 6));
order = [find(q.g == 1, 1), find(q.g == 2, 1), find(q.g == 3, 1), find(q.out, 1)];
R = add(R, 'Cold start: PFC, then LLC, then outputs', issorted(order, 'strictascend'), sprintf('outputs on after %.3f s', num.t_start));
R = add(R, 'Mains failure at full load: outputs never switch off', q.n_off == 0 && q.out(end), sprintf('lowest bus %.2f V', num.v48_min));
R = add(R, 'Battery switch closes in less than 10 us', q.t_hw < p.t_ups_max, sprintf('%.0f us', q.t_hw*1e6));
R = add(R, 'Battery take-over current stays at the 60 A limit', num.i_pack_peak <= p.I_pack_lim, sprintf('%.1f A', num.i_pack_peak));
R = add(R, 'Mains returns: load goes back to the grid by itself', q.mode(end) == 3 && ~q.dis(end), sprintf('%.2f s after the mains', num.t_return));
R = add(R, 'Going back does not pull the 400 V bus under 350 V', num.v400_min_return > p.V400_off, sprintf('lowest %.1f V', num.v400_min_return));

% 2 A short gap of one half cycle must not start the battery
q = sim_one(p, base, z(1.5,'ac',0, 1.51,'ac',1), 2.5);  num.v400_gap = min(q.v400(q.t > 1.5));
R = add(R, 'Mains gap of 10 ms: no change to battery', isnan(q.t_hw) && ~any(q.dis), sprintf('400 V bus falls to %.1f V', num.v400_gap));

% 3 A hardware fault stops everything and stays latched until a reset
q = sim_one(p, base, z(1.5,'fault',1, 1.6,'fault',0, 3.0,'reset',1, 3.01,'reset',0), 5);  save_trace(here, 'fault_lockout', q, 1.3, 4.2);
w = q.t > 1.502 & q.t < 2.99;
R = add(R, 'Hardware fault: every stage off, although the fault has gone', ~any(q.out(w) | q.dis(w) | q.g(w) > 0), sprintf('V48 %.1f V before the reset', q.v48(find(q.t > 2.98, 1))));
R = add(R, 'After a reset the system starts again', q.mode(end) == 3 && q.out(end), 'grid mode');

% 3b A fault much shorter than 1 ms: the supervisor can miss it, the hardware latch must not
q = sim_one(p, base, z(1.5002,'fault',1, 1.50021,'fault',0), 2);  w = q.t > 1.502;
R = add(R, 'Fault of only 10 us: still latched, every stage off', ~any(q.out(w) | q.dis(w)) && all(q.trip(w)), sprintf('mode %d', q.mode(end)));

% 4 The same fault while the battery carries the load
q = sim_one(p, base, z(1.5,'ac',0, 2.0,'fault',1), 3);
w = q.t > 2.002;  R = add(R, 'Hardware fault in battery mode: battery switch opens', ~any(q.dis(w) | q.out(w)), sprintf('mode %d', q.mode(end)));

% 5 Battery empty and no mains, then the mains returns
q = sim_one(p, base, z(1.5,'ac',0, 2.2,'batt',0, 3.0,'ac',1), 5);
w = q.t > 2.21 & q.t < 2.99;
R = add(R, 'Battery empty, no mains: lockout with everything off', all(q.mode(w) == 5) && ~any(q.out(w)), 'reason: no source');
R = add(R, 'Mains returns: this lockout clears without a reset', q.mode(end) == 3 && q.out(end), 'grid mode');

% 6 Start without mains
b6 = base;  b6.ac = 0;  q = sim_one(p, b6, z(9,'ac',0), 1.5);  k = find(q.out, 1);
R = add(R, 'Start from the battery alone', q.mode(end) == 4 && ~isempty(k), sprintf('outputs on after %.3f s', q.t(k)));

% 7 Mains failure without a battery
b7 = base;  b7.batt = 0;  q = sim_one(p, b7, z(1.5,'ac',0), 3.5);  k = find(q.t > 1.5 & ~q.out, 1);  num.holdup = q.t(k) - 1.5;
R = add(R, 'No battery: outputs switch off cleanly', ~q.out(end) && q.n_off == 1, sprintf('%.1f ms after the mains', num.holdup*1e3));

% 8 Energy comes back from the bench output
b8 = base;  b8.load = 0.02;  q = sim_one(p, b8, z(1.5,'regen',150, 1.8,'regen',0), 2.2);  save_trace(here, 'regen', q, 1.4, 2.0);
num.regen_vmax = max(q.v48);  num.regen_wh = q.e_chg;
R = add(R, 'Returned energy of 150 W goes into the pack', num.regen_vmax < 52 && ~any(q.trip), sprintf('highest bus %.2f V', num.regen_vmax));
b8.batt = 0;  q = sim_one(p, b8, z(1.5,'regen',150, 1.8,'regen',0), 2.2);  num.regen_nobatt = max(q.v48);  k = find(q.trip, 1);  num.regen_trip = q.t(k) - 1.5;
R = add(R, 'The same without a battery: the 62 V trip acts', any(q.trip), sprintf('after %.1f ms', num.regen_trip*1e3));

% 9 What happens with a plain ideal diode that is always connected
b9 = base;  b9.hold = false;  q = sim_one(p, b9, z(9,'ac',1), 2);  w = q.t > 1.5;
num.plain_v48 = mean(q.v48(w));  num.plain_ipack = mean(q.ipack(w));  num.plain_illc = mean(q.illc(w));
fprintf('\nPlain ideal diode with mains present: bus %.2f V, pack %.2f A, LLC %.2f A\n', num.plain_v48, num.plain_ipack, num.plain_illc);

%% C. Check the bus model against the switching model of PFC guide 8 (500 W to 1000 W and back)
[lo, hi] = bus_step(p, 500, 1000);  num.g8_up_min = lo;  [~, hi] = bus_step(p, 1000, 500);  num.g8_dn_max = hi;
fprintf('Bus model: 500 to 1000 W lowest %.1f V, 1000 to 500 W highest %.1f V (without the 100 Hz ripple)\n', num.g8_up_min, num.g8_dn_max);

%% Report
R = cell2table(R, 'VariableNames', {'Test', 'Pass', 'Value'});  disp(R);
fprintf('%d of %d tests passed\n', sum(R.Pass), height(R));
disp(num);
num.tests = table2struct(R);  num.P_load = p.P_load;
fid = fopen(fullfile(here, 'results.json'), 'w');  fwrite(fid, jsonencode(num, 'PrettyPrint', true));  fclose(fid);

function R = add(R, name, ok, val), R(end+1, :) = {string(name), logical(ok), string(val)}; end

function q = sim_one(p, x, ev, t_end)
% One run. Step 2 us; the supervisor runs every 1 ms; traces are kept every 0.1 ms.
dt = 2e-6;  N = round(t_end/dt);  M = 50;  K = floor(N/M);
q.t = zeros(K,1);  q.v400 = q.t;  q.vllc = q.t;  q.v48 = q.t;  q.ipack = q.t;  q.illc = q.t;
q.mode = q.t;  q.g = q.t;  q.out = false(K,1);  q.dis = q.out;  q.trip = q.out;  q.ac = q.out;
ac = x.ac > 0;  batt = x.batt > 0;  Pl = x.load*p.P_load;  Vp = x.pack;  Pr = x.regen;  fnow = false;  rst = false;
v4 = 0;  vl = 0;  v = 0;  xi = 0;  ref4 = 0;  xl = 0;  refl = 0;  flt = false;  dis = false;  tc = -1;  t_bias = 0;  s = [];
cmd = struct('pfc_en',false,'llc_en',false,'dis_en',false,'arm_ups',false,'chg_en',false,'out_en',false,'clear',false);
llc_hw = false;  out_hw = false;  e_chg = 0;  q.t_hw = NaN;  q.t_ups = NaN;  q.i_pack_peak = 0;  j = 0;  dis_old = false;  q.n_off = 0;  out_old = false;
F = zeros(4000, 4);  nf = 0;  ring = zeros(200, 4);  ir = 0;
et = [ev{:,1}];  ne = 1;
for k = 1:N
    t = k*dt;
    while ne <= numel(et) && t >= et(ne)
        switch ev{ne,2}
            case 'ac', ac = ev{ne,3} > 0;   case 'batt', batt = ev{ne,3} > 0;  case 'fault', fnow = ev{ne,3} > 0;
            case 'regen', Pr = ev{ne,3};    case 'reset', rst = ev{ne,3} > 0;
        end
        ne = ne + 1;
    end
    % Tier 1: the fault latch and the enable chain with hysteresis
    if fnow || v > p.V48_ovp, flt = true; end
    if v4 > p.V400_on, llc_hw = true; elseif v4 < p.V400_off, llc_hw = false; end
    if v > p.V48_on, out_hw = true; elseif v < p.V48_off, out_hw = false; end
    pfc = cmd.pfc_en && ~flt;  llc = cmd.llc_en && llc_hw && ~flt;  out = cmd.out_en && out_hw && ~flt;
    if out_old && ~out, q.n_off = q.n_off + 1; end               % counted at every step, so a short gap is not missed
    out_old = out;
    % Battery switch: closed by the supervisor, or by the hardware comparator after its delay
    if flt || ~batt, dis = false;  tc = -1;
    elseif ~x.hold, dis = cmd.arm_ups || dis;
    elseif cmd.dis_en, dis = true;
    elseif dis && ~cmd.dis_en && tc < 0, dis = false;
    end
    if x.hold && ~dis && cmd.arm_ups && ~flt && v < p.V48_ups
        if tc < 0, tc = t; end
        if t - tc >= p.t_ups_act, dis = true;  q.t_hw = t - tc;  q.t_ups = t; end
    end
    if cmd.dis_en, tc = -1; end
    % 400 V bus: energy balance and the voltage loop of guide 8
    if ac, v_pk = 230*sqrt(2); else, v_pk = 0; end
    Pin = 0;
    if pfc
        if ref4 == 0, ref4 = v4; xi = 0; end
        ref4 = min(p.V400_nom, ref4 + dt*(p.V400_nom - 325)/p.t_pfc_ramp);  er = ref4 - v4;
        if ac
            u = p.Kp_v400*er + xi;  Pin = min(max(u, 0), p.P_pfc_max);
            if u == Pin, xi = xi + p.Ki_v400*er*dt; end          % frozen when the mains is missing or the limit is reached
        end
    else, ref4 = 0;
    end
    ipre = max(0, (v_pk - v4)/70);                                % precharge through the NTC resistor
    % LLC: voltage loop with a current limit
    il = 0;
    if llc
        refl = min(p.V48_nom, refl + dt*p.V48_nom/p.t_llc_ramp);  er = refl - vl;
        u = 20*er + xl;  il = min(max(u, 0), p.I_llc_max);  if u == il, xl = xl + 2.5e4*er*dt; end
    else, refl = vl;  xl = 0;
    end
    v4 = max(0, v4 + dt/p.C400*(ipre + (Pin - il*vl/p.eta_LLC)/max(v4, 50)));
    % 48 V bus
    id = max(0, (vl - v)/p.R_llc_path);
    ib = 0;  if dis, ib = min(max(0, (Vp - v)/p.R_pack_path), p.I_pack_lim); end
    if dis && Pr > 0 && cmd.dis_en, ib = (Vp - v)/p.R_pack_path; end   % battery mode: both switches closed
    iload = 0;  if out, iload = Pl/max(v, 20); end
    ich = 0;  if cmd.chg_en && ~flt && ~dis && v > p.V48_regen, ich = min((v - p.V48_regen)*20, p.P_chg_max/v); end
    ireg = 0;  if Pr > 0 && ~flt, ireg = Pr/max(v, 20); end
    vl = max(0, vl + dt/p.C_LLC*(il - id - vl/2000));
    v  = max(0, v + dt/p.C48*(id + ib + ireg - iload - ich - v/2000));
    e_chg = e_chg + ich*v*dt;  q.i_pack_peak = max(q.i_pack_peak, ib);
    if t_bias < 0.05 && (ac || batt), t_bias = t_bias + dt; end
    % Tier 2, every 1 ms
    if mod(k, 500) == 0
        in = struct('bias_ok', t_bias >= 0.05 && (ac || batt || v4 > 100), 'ac_ok', ac, 'V400', v4, 'V_LLC', vl, 'V48', v, 'V_pack', Vp, ...
            'batt_ok', batt, 'fault', flt, 'fault_now', fnow, 'dis_on', dis && x.hold, 'reset', rst);
        [s, cmd] = HBPS_S0_supervisor(s, in, p);
        if cmd.clear, flt = fnow; end
    end
    % Fast record round the switch-over
    ir = mod(ir, 200) + 1;  ring(ir, :) = [t, v, vl, ib];
    if dis && ~dis_old && isnan(sum(F(1,:))) == 0 && nf == 0 && ~isnan(q.t_ups)
        F(1:200, :) = ring([ir+1:200, 1:ir], :);  nf = 200;
    elseif nf > 0 && nf < 700, nf = nf + 1;  F(nf, :) = [t, v, vl, ib];
    end
    dis_old = dis;
    if mod(k, M) == 0
        j = j + 1;  q.t(j) = t;  q.v400(j) = v4;  q.vllc(j) = vl;  q.v48(j) = v;  q.ipack(j) = ib;  q.illc(j) = id;
        q.out(j) = out;  q.dis(j) = dis;  q.trip(j) = flt;  q.ac(j) = ac;
        if ~isempty(s), q.mode(j) = s.mode;  q.g(j) = s.g; end
    end
end
q.fast = F(1:nf, :);  q.e_chg = e_chg/3600;
end

function [lo, hi] = bus_step(p, P1, P2)
dt = 1e-5;  v = p.V400_nom;  xi = P1;  lo = v;  hi = v;
for k = 1:round(0.4/dt)
    er = p.V400_nom - v;  Pin = max(0, p.Kp_v400*er + xi);  xi = xi + p.Ki_v400*er*dt;
    v = v + dt/p.C400*(Pin - P2)/v;  lo = min(lo, v);  hi = max(hi, v);
end
end

function save_trace(here, name, q, t1, t2)
w = find(q.t >= t1 & q.t <= t2);  w = w(1:max(1, floor(numel(w)/2500)):end);
T = table(q.t(w), q.v400(w), q.vllc(w), q.v48(w), q.ipack(w), q.illc(w), q.mode(w), q.g(w), double(q.out(w)), double(q.dis(w)), double(q.ac(w)), ...
    'VariableNames', {'t_s','V400_V','V_LLC_V','V48_V','I_pack_A','I_LLC_A','mode','grid_chain','outputs_on','battery_on','mains_on'});
writetable(T, fullfile(here, 'traces', [name '.csv']));
end

function save_fast(here, name, q)
writetable(array2table(q.fast, 'VariableNames', {'t_s','V48_V','V_LLC_V','I_pack_A'}), fullfile(here, 'traces', [name '.csv']));
end
