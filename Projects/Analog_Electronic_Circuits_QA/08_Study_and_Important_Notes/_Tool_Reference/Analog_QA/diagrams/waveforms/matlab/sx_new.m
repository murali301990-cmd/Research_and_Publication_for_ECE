function m = sx_new(name)
%SX_NEW Create an empty Simscape model with a solver configuration and ground 'G'.
if bdIsLoaded(name), close_system(name, 0); end
load_system('fl_lib'); load_system('nesl_utility');
new_system(name); m = name;
addb(m, 'nesl_utility/Solver Configuration', 'SC');
addb(m, 'fl_lib/Electrical/Electrical Elements/Electrical Reference', 'G');
cn(m, 'SC', 'R1', 'G', 'L1');
set_param(m, 'Solver', 'daessc', 'RelTol', '1e-5', 'SimscapeLogType', 'all', ...
    'ReturnWorkspaceOutputs', 'on');
end
