function aux_build_simulink(c, model, folder)
%AUX_BUILD_SIMULINK Signal-flow model: integrators around the circuit equations.
if bdIsLoaded(model), close_system(model, 0); end
new_system(model);
var = ['NET' c.id];
assignin('base', var, aux_compile(c));
net = evalin('base', var);
nx = numel(net.x0);  np = size(c.probes,1);
set_param(model, 'SolverType','Variable-step', 'Solver','ode15s', 'StopTime',num2str(c.tstop,17), ...
    'MaxStep',num2str(c.tstop/4000), 'RelTol','1e-6', 'ReturnWorkspaceOutputs','on', ...
    'PreLoadFcn', sprintf(['addpath(fileparts(fileparts(which(''%s''))));' newline '%s = aux_compile(aux_circuits(''%s''));'], model, var, c.id));
b = @(lib, name, pos, varargin) add_block(lib, [model '/' name], 'Position', pos, varargin{:});
b('simulink/Sources/Clock', 'Time', [40 40 60 60]);
b('simulink/Signal Routing/Mux', 'Mux', [110 35 115 135], 'Inputs','2');
b('simulink/User-Defined Functions/Interpreted MATLAB Function', 'Circuit_Equations', [160 60 300 110], ...
    'MATLABFcn', sprintf('aux_net(u, %s)', var), 'OutputDimensions', num2str(nx+np), 'Output1D','on');
b('simulink/Signal Routing/Demux', 'Split', [340 35 345 135], 'Outputs', sprintf('[%d %d]', nx, np));
b('simulink/Continuous/Integrator', 'States_vC_iL', [380 45 420 75], 'InitialCondition', [var '.x0']);
b('simulink/Sinks/To Workspace', 'log', [380 100 440 125], 'VariableName','probes', 'SaveFormat','Timeseries');
add_line(model, 'Time/1', 'Mux/1');
add_line(model, 'Mux/1', 'Circuit_Equations/1');
add_line(model, 'Circuit_Equations/1', 'Split/1');
add_line(model, 'Split/1', 'States_vC_iL/1');
add_line(model, 'Split/2', 'log/1');
add_line(model, 'States_vC_iL/1', 'Mux/2', 'autorouting','on');
save_system(model, fullfile(folder, [model '.slx']));
end
