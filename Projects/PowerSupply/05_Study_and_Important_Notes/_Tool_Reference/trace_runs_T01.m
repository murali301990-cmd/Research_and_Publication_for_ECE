function R = trace_runs_T01()
%TRACE_RUNS_T01  The runs and the moments for the block-by-block tables of topic 1 (used by trace_model.m).
A = evalin('base', 'AcIn');  t45 = 0.78 + 2.5e-3;                       % 45 degrees after the zero crossing of the mains
R = struct('name', 'P', 'about', 'full load at 85 V, 45 degrees', 't', t45 + [0 1e-4 -1e-4], 'parts', true, ...
    'set', {{'Grid.V_vec', (85 + A.P_in/85*(A.R_L + A.R_N))*[1 1], 'Down.V_bus0', 400, 'AcIn.t_good', 5e-3, 'SimCtrl.T_stop', 0.80}});
R(2) = struct('name', 'A', 'about', 'switch-on at the crest of 265 V', 't', [0.1 0.225 0.3], 'parts', false, 'set', {{'Grid.V_vec', [265 265], 'Grid.phase', pi/2, 'SimCtrl.T_stop', 0.31}});
R(3) = struct('name', 'D', 'about', 'mains missing from 700 ms, 230 V', 't', 0.7 + [0.009 0.025], 'parts', false, 'set', {{'Grid.V_vec', [232 232], 'Grid.t_plug', [0 0.7 0.700001 9], 'Grid.plug', [1 1 0 0], 'SimCtrl.T_stop', 0.73}});
end
