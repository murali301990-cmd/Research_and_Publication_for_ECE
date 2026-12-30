function R = trace_runs_T02()
%TRACE_RUNS_T02  The runs and the moments for the block-by-block tables of topic 2 (used by trace_model.m).
A = evalin('base', 'AcIn');  F = evalin('base', 'Fe');  t45 = 0.78 + 2.5e-3;  d = [0 1e-4 -1e-4];             % 45 degrees after the zero crossing of the mains
full = @(P) {'AcIn.t_good', 5e-3, 'Grid.V_vec', (85 + P/85*(A.R_L + A.R_N))*[1 1], 'Down.V_bus0', 400, 'SimCtrl.T_stop', 0.80};
bench = {'AcIn.t_good', 5e-3, 'Grid.V_vec', [230 230], 'AcIn.t_pfc', 9, 'Down.V_bus0', 400, 'Down.load_kind', 2, 'Fe.C_in', 1e-9, 'SimCtrl.T_stop', 0.08};
R = struct('name', 'B', 'about', 'diode bridge, full load at 85 V, 45 degrees', 't', t45 + d, 'parts', true, 'set', {full(A.P_in)});
R(2) = struct('name', 'H', 'about', 'half wave, 230 V, 100 ohm, 45 degrees', 't', 0.0625 + d, 'parts', true, 'set', {[bench {'Fe.mode', 1}]});
R(3) = struct('name', 'W', 'about', 'full wave with centre tap, 230 V, 100 ohm, 45 degrees', 't', 0.0625 + d, 'parts', true, 'set', {[bench {'Fe.mode', 2}]});
R(4) = struct('name', 'Y', 'about', 'thyristor bridge, 90 degrees, 230 V, 100 ohm, 135 degrees', 't', 0.0675 + d, 'parts', true, 'set', {[bench {'Fe.mode', 4}]});
R(5) = struct('name', 'M', 'about', 'active bridge, full load at 85 V, 45 degrees', 't', t45 + d, 'parts', true, 'set', {[full(A.P_in - F.P_save) {'Fe.mode', 5}]});
end
