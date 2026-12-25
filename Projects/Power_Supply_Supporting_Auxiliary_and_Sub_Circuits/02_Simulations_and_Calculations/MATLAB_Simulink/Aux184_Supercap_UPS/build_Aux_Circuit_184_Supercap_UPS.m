function build_Aux_Circuit_184_Supercap_UPS()
%BUILD_AUX_CIRCUIT_184_SUPERCAP_UPS Build the Simscape Electrical model.
modelName = 'Aux184_Supercap_Backup_System';
here = fileparts(mfilename('fullpath'));
if bdIsLoaded(modelName), close_system(modelName, 0); end
load_system('ee_lib'); load_system('fl_lib'); load_system('nesl_utility');
new_system(modelName);
set_param(modelName, 'SolverType','Variable-step', 'Solver','ode23t', ...
    'StopTime','P.t_stop', 'MaxStep','0.01', 'RelTol','1e-5', ...
    'PreLoadFcn','P = aux184_params;', 'ReturnWorkspaceOutputs','on');
assignin('base', 'P', aux184_params());

el  = 'fl_lib/Electrical/Electrical Elements/';
src = ['fl_lib/Electrical/Electrical Sources/Controlled Current' newline 'Source'];
vs  = 'fl_lib/Electrical/Electrical Sensors/Voltage Sensor';
p2s = ['nesl_utility/PS-Simulink' newline 'Converter'];
s2p = ['nesl_utility/Simulink-PS' newline 'Converter'];

%% Supercapacitor stack with active balancer (masked subsystem)
sub = [modelName '/Supercap_Stack_Active_Balancer'];
add_block('built-in/Subsystem', sub, 'Position', [330 120 500 260]);
add_block('nesl_utility/Connection Port', [sub '/POS'], 'Position', [30 40 60 60], 'Side','Left');
add_block('nesl_utility/Connection Port', [sub '/NEG'], 'Position', [30 700 60 720], 'Side','Left');
add_block('simulink/Sources/In1', [sub '/BAL_EN'], 'Position', [30 8 60 22]);
add_block('simulink/Signal Routing/Mux', [sub '/Vc_Mux'], 'Position', [720 60 725 640], 'Inputs','4');
add_block('simulink/Sinks/Out1', [sub '/V_CELLS'], 'Position', [770 343 800 357]);
add_line(sub, 'Vc_Mux/1', 'V_CELLS/1');
prevNode = 'POS/RConn1';
for k = 1:4
    y = 80 + (k-1)*150;
    n = @(s) sprintf('%s%d', s, k);
    cell_k = [sub '/' n('SC_Cell_')];
    add_block('ee_lib/Passive/Supercapacitor', cell_k, 'Position', [140 y 180 y+40], 'Orientation','down');
    % branches 2 and 3 are made negligible: each cell behaves as C + ESR
    set_param(cell_k, 'R', '[ESR_cell 1e6 1e6]', 'C', sprintf('[C_vec(%d) 1e-3 1e-3]', k), ...
        'Kv', '1e-9', ...
        'vc1_specify','on', 'vc1','V_init_cell', 'vc1_priority','High', ...
        'vc2_specify','on', 'vc2','V_init_cell', 'vc2_priority','High', ...
        'vc3_specify','on', 'vc3','V_init_cell', 'vc3_priority','High');
    add_block(vs,  [sub '/' n('Vs')],   'Position', [230 y 270 y+40], 'Orientation','down');
    add_block(src, [sub '/' n('Ibal')], 'Position', [320 y 360 y+40], 'Orientation','down');
    add_block(p2s, [sub '/' n('P2S')],  'Position', [400 y-20 430 y+5], 'Unit','V');
    add_block('simulink/Math Operations/Sum', [sub '/' n('Dv')], 'Position', [460 y 480 y+20], 'Inputs','+-');
    add_block('simulink/Math Operations/Gain', [sub '/' n('Kb')], 'Position', [500 y-5 540 y+25], 'Gain','P.K_bal');
    add_block('simulink/Discontinuities/Saturation', [sub '/' n('Lim')], 'Position', [560 y-5 590 y+25], ...
        'UpperLimit','P.I_bal', 'LowerLimit','-P.I_bal');
    add_block('simulink/Math Operations/Product', [sub '/' n('En')], 'Position', [610 y 640 y+30]);
    add_block(s2p, [sub '/' n('S2P')], 'Position', [610 y+55 640 y+80], 'Unit','A', 'Orientation','left');
    add_block('simulink/Continuous/Transfer Fcn', [sub '/' n('Lag')], 'Position', [650 y+55 690 y+80], ...
        'Numerator','1', 'Denominator','[P.tau_i 1]', 'Orientation','left');
    % power wiring: cells in series, sensor and balancer across each cell
    cp = get_param(cell_k, 'PortHandles');
    add_line(sub, prevNode, [n('SC_Cell_') '/LConn1'], 'autorouting','on');
    add_line(sub, [n('SC_Cell_') '/LConn1'], [n('Vs') '/LConn1'], 'autorouting','on');
    vp = get_param([sub '/' n('Vs')], 'PortHandles');       % RConn: [V(PS), negative]
    add_line(sub, cp.RConn(1), vp.RConn(2), 'autorouting','on');
    % current source (positive current leaves at LConn1): positive control pulls
    % current out of the upper terminal and returns it to the lower one
    ip = get_param([sub '/' n('Ibal')], 'PortHandles');     % LConn(1), RConn: [iT(PS), terminal]
    up = get_param([sub '/' n('Vs')], 'PortHandles');
    add_line(sub, up.LConn(1), ip.RConn(2), 'autorouting','on');
    add_line(sub, cp.RConn(1), ip.LConn(1), 'autorouting','on');
    q = get_param([sub '/' n('P2S')], 'PortHandles');
    add_line(sub, vp.RConn(1), q.LConn(1), 'autorouting','on');
    r = get_param([sub '/' n('S2P')], 'PortHandles');
    add_line(sub, r.RConn(1), ip.RConn(1), 'autorouting','on');
    add_line(sub, [n('P2S') '/1'], [n('Dv') '/1']);
    add_line(sub, [n('P2S') '/1'], sprintf('Vc_Mux/%d', k), 'autorouting','on');
    add_line(sub, [n('Dv') '/1'], [n('Kb') '/1']);
    add_line(sub, [n('Kb') '/1'], [n('Lim') '/1']);
    add_line(sub, [n('Lim') '/1'], [n('En') '/1']);
    add_line(sub, 'BAL_EN/1', [n('En') '/2'], 'autorouting','on');
    add_line(sub, [n('En') '/1'], [n('Lag') '/1'], 'autorouting','on');
    add_line(sub, [n('Lag') '/1'], [n('S2P') '/1'], 'autorouting','on');
    prevNode = [n('SC_Cell_') '/RConn1'];
end
add_line(sub, 'SC_Cell_4/RConn1', 'NEG/RConn1', 'autorouting','on');
% balancing target = a quarter of the stack voltage
add_block('simulink/Math Operations/Sum', [sub '/V_sum'], 'Position', [750 700 780 730], 'Inputs','++++');
add_block('simulink/Math Operations/Gain', [sub '/Quarter'], 'Position', [800 700 840 730], 'Gain','1/4', 'Orientation','right');
for k = 1:4
    add_line(sub, sprintf('P2S%d/1', k), sprintf('V_sum/%d', k), 'autorouting','on');
    add_line(sub, 'Quarter/1', sprintf('Dv%d/2', k), 'autorouting','on');
end
add_line(sub, 'V_sum/1', 'Quarter/1');

%% Mask
m = Simulink.Mask.create(sub);
m.Display = 'disp(sprintf(''4S Supercap Stack\nActive Equalizer''))';
m.addParameter('Type','edit', 'Name','C_vec',       'Prompt','Cell Capacitances [C1 C2 C3 C4] (F):', 'Value','P.C_vec');
m.addParameter('Type','edit', 'Name','ESR_cell',    'Prompt','Single-Cell ESR (Ohm):',               'Value','P.ESR_cell');
m.addParameter('Type','edit', 'Name','V_sc_max',    'Prompt','Stack CV Float Voltage (V):',          'Value','P.V_sc_max');
m.addParameter('Type','edit', 'Name','V_init_cell', 'Prompt','Initial Cell Voltage (V):',            'Value','P.V_init_cell');
m.addParameter('Type','edit', 'Name','P_load_W',    'Prompt','Holdup Constant Power Load (W):',      'Value','P.P_load_W');
m.Initialization = strjoin({ ...
    'C_eq = 1 / sum(1 ./ C_vec);', ...
    'ESR_tot = 4 * ESR_cell;', ...
    'E_usable_J = 0.5 * C_eq * (V_sc_max^2 - 5.0^2) * 0.92;', ...
    't_holdup_est = E_usable_J / P_load_W;'}, newline);

%% Top level: charger / backup converter as one bidirectional current source
aux184_controller([modelName '/Controller']);
set_param([modelName '/Controller'], 'Position', [60 140 190 220]);
add_block(src, [modelName '/U1_Converter'], 'Position', [260 160 300 200], 'Orientation','up');
add_block(vs,  [modelName '/V_Stack'],      'Position', [560 160 600 200], 'Orientation','down');
add_block([el 'Electrical Reference'], [modelName '/GND'], 'Position', [420 330 450 360]);
add_block(['nesl_utility/Solver' newline 'Configuration'], [modelName '/Solver_Config'], 'Position', [500 330 560 360]);
add_block(s2p, [modelName '/S2P_I'], 'Position', [210 100 240 125], 'Unit','A');
add_block(p2s, [modelName '/P2S_V'], 'Position', [620 120 650 145], 'Unit','V');

h = @(name) get_param([modelName '/' name], 'PortHandles');
u = h('U1_Converter'); st = h('Supercap_Stack_Active_Balancer'); vm = h('V_Stack');
g = h('GND'); sc = h('Solver_Config'); a = h('S2P_I'); bb = h('P2S_V'); ct = h('Controller');
wire = @(x, y) add_line(modelName, x, y, 'autorouting','on');
% positive control: current enters the stack at POS and returns through NEG
wire(u.LConn(1), st.LConn(1));
wire(u.RConn(2), st.LConn(2));
wire(st.LConn(1), vm.LConn(1));
wire(st.LConn(2), vm.RConn(2));
wire(st.LConn(2), g.LConn(1));
wire(st.LConn(2), sc.RConn(1));
wire(ct.Outport(1), a.Inport(1));
wire(a.RConn(1), u.RConn(1));
wire(vm.RConn(1), bb.LConn(1));
wire(bb.Outport(1), ct.Inport(1));
wire(ct.Outport(2), st.Inport(1));

%% Logging
log = @(name, port, var) add_block('simulink/Sinks/To Workspace', [modelName '/' name], ...
    'VariableName',var, 'SaveFormat','Timeseries', 'Position',port);
log('log_v', [700 118 760 146], 'v_stack');   wire('P2S_V/1', 'log_v/1');
log('log_c', [700 220 760 248], 'v_cells');   wire('Supercap_Stack_Active_Balancer/1', 'log_c/1');
log('log_i', [260  60 320  88], 'i_stack');   wire('Controller/1', 'log_i/1');

save_system(modelName, fullfile(here, [modelName '.slx']));
fprintf('Built %s.slx\n', modelName);
end
