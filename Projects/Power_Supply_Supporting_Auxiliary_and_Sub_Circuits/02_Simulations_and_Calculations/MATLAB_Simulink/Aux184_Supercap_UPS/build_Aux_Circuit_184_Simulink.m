function build_Aux_Circuit_184_Simulink()
%BUILD_AUX_CIRCUIT_184_SIMULINK Signal-flow (equation) model of the same circuit.
%  Cell k:  C_k dvc_k/dt = i_stack - ib_k,  v_k = vc_k + ESR*(i_stack - ib_k)
modelName = 'Aux184_Supercap_Backup_Simulink';
here = fileparts(mfilename('fullpath'));
if bdIsLoaded(modelName), close_system(modelName, 0); end
new_system(modelName);
set_param(modelName, 'SolverType','Variable-step', 'Solver','ode23t', ...
    'StopTime','P.t_stop', 'MaxStep','0.01', 'RelTol','1e-5', ...
    'PreLoadFcn','P = aux184_params;', 'ReturnWorkspaceOutputs','on');
assignin('base', 'P', aux184_params());

aux184_controller([modelName '/Controller']);
set_param([modelName '/Controller'], 'Position', [60 200 190 280]);
b = @(lib, name, pos, varargin) add_block(lib, [modelName '/' name], 'Position', pos, varargin{:});
w = @(s, d) add_line(modelName, s, d, 'autorouting','on');
b('simulink/Math Operations/Sum','i_cell',[330 200 350 220], 'Inputs','+-');
b('simulink/Math Operations/Gain','InvC',[400 195 460 225], 'Gain','1./P.C_vec');
b('simulink/Continuous/Integrator','vc',[500 195 530 225], 'InitialCondition','P.V_init_cell*ones(1,4)');
b('simulink/Math Operations/Gain','ESR',[400 130 460 160], 'Gain','P.ESR_cell');
b('simulink/Math Operations/Sum','v_cell',[580 195 600 215], 'Inputs','++');
b('simulink/Math Operations/Sum','v_stack_sum',[650 195 680 225], 'Inputs','1', 'IconShape','rectangular');
b('simulink/Math Operations/Gain','Quarter',[650 320 700 350], 'Gain','1/4', 'Orientation','left');
b('simulink/Math Operations/Sum','dv',[580 320 600 340], 'Inputs','+-', 'Orientation','left');
b('simulink/Math Operations/Gain','K_bal',[520 315 560 345], 'Gain','P.K_bal', 'Orientation','left');
b('simulink/Discontinuities/Saturation','I_lim',[470 315 500 345], 'UpperLimit','P.I_bal', ...
    'LowerLimit','-P.I_bal', 'Orientation','left');
b('simulink/Math Operations/Product','En',[410 315 440 345], 'Orientation','left');
b('simulink/Continuous/State-Space','Bal_Lag',[320 315 380 345], 'A','-eye(4)/P.tau_i', ...
    'B','eye(4)/P.tau_i', 'C','eye(4)', 'D','zeros(4)', 'Orientation','left');

w('Controller/1','i_cell/1');  w('Bal_Lag/1','i_cell/2');
w('i_cell/1','InvC/1');  w('InvC/1','vc/1');  w('i_cell/1','ESR/1');
w('vc/1','v_cell/1');  w('ESR/1','v_cell/2');  w('v_cell/1','v_stack_sum/1');
w('v_stack_sum/1','Controller/1');  w('v_stack_sum/1','Quarter/1');
w('v_cell/1','dv/1');  w('Quarter/1','dv/2');  w('dv/1','K_bal/1');  w('K_bal/1','I_lim/1');
w('I_lim/1','En/1');  w('Controller/2','En/2');  w('En/1','Bal_Lag/1');

log = @(name, pos, var) b('simulink/Sinks/To Workspace', name, pos, 'VariableName',var, 'SaveFormat','Timeseries');
log('log_v', [740 195 800 223], 'v_stack');  w('v_stack_sum/1','log_v/1');
log('log_c', [650 130 710 158], 'v_cells');  w('v_cell/1','log_c/1');
log('log_i', [260 100 320 128], 'i_stack');  w('Controller/1','log_i/1');
save_system(modelName, fullfile(here, [modelName '.slx']));
fprintf('Built %s.slx\n', modelName);
end
