function aux_build_simscape(c, model, folder)
%AUX_BUILD_SIMSCAPE Simscape Electrical (Foundation library) model from the netlist.
if bdIsLoaded(model), close_system(model, 0); end
load_system('fl_lib'); load_system('nesl_utility');
new_system(model);
net = aux_compile(c);
set_param(model, 'SolverType','Variable-step', 'Solver','ode15s', 'StopTime',num2str(c.tstop,17), ...
    'MaxStep',num2str(c.tstop/4000), 'RelTol','1e-6', 'ReturnWorkspaceOutputs','on');
el  = 'fl_lib/Electrical/Electrical Elements/';
s2p = ['nesl_utility/Simulink-PS' newline 'Converter'];
p2s = ['nesl_utility/PS-Simulink' newline 'Converter'];
add = @(lib, name, pos, varargin) add_block(lib, [model '/' name], 'Position', pos, varargin{:});
num = @(x) mat2str(x, 15);
nn = net.nn;  term = cell(nn+1, 1);          % port handles on each node (end = ground)
slot = @(i) i + (i==0)*(nn+1);
ph = @(name) get_param([model '/' name], 'PortHandles');

add('simulink/Sources/Clock', 'Time', [20 20 40 40]);
col = 5;
for k = 1:numel(net.els)
    q = net.els(k);
    x = 120 + mod(k-1,col)*220;  y = 100 + floor((k-1)/col)*170;
    pos = [x y x+40 y+40];
    switch q.type
        case 'R'
            add([el 'Resistor'], q.name, pos, 'R', num(q.val));
        case 'C'
            add([el 'Capacitor'], q.name, pos, 'c', num(q.val), 'r', num(net.esr), 'g','1e-9', ...
                'vc_specify','on', 'vc', num(q.ic), 'vc_priority','High');
        case 'L'
            add([el 'Inductor'], q.name, pos, 'l', num(q.val), 'r','0', 'g','1e-9', ...
                'i_L_specify','on', 'i_L', num(q.ic), 'i_L_priority','High');
        case 'D'
            add([el 'Diode'], q.name, pos, 'Vf', num(q.val(1)), 'Ron', num(q.val(2)), 'Goff','1e-7');
        case 'S'
            add([el 'Switch'], q.name, pos, 'R_closed','0.02', 'G_open','1e-6', 'Threshold','0.5');
        case 'V'
            add(['fl_lib/Electrical/Electrical Sources/Controlled Voltage' newline 'Source'], q.name, pos);
        case 'I'
            add(['fl_lib/Electrical/Electrical Sources/Controlled Current' newline 'Source'], q.name, pos);
    end
    p = ph(q.name);
    switch q.type
        case {'R','C','L','D'}, t1 = p.LConn(1); t2 = p.RConn(1); ctl = [];
        case {'S','V'},         t1 = p.LConn(1); t2 = p.RConn(2); ctl = p.RConn(1);
        case 'I',               t1 = p.RConn(2); t2 = p.LConn(1); ctl = p.RConn(1);  % out of LConn1
    end
    term{slot(q.n1)}(end+1) = t1;
    term{slot(q.n2)}(end+1) = t2;
    if ~isempty(ctl)
        if isscalar(q.val)
            add('simulink/Sources/Constant', [q.name '_w'], [x-90 y+50 x-50 y+70], 'Value', num(q.val));
        else
            add('simulink/Lookup Tables/1-D Lookup Table', [q.name '_w'], [x-90 y+50 x-50 y+80], ...
                'BreakpointsForDimension1', num(q.val(:,1).'), 'Table', num(q.val(:,2).'), ...
                'InterpMethod','Linear point-slope', 'ExtrapMethod','Clip');
            add_line(model, 'Time/1', [q.name '_w/1'], 'autorouting','on');
        end
        unit = '1';  if q.type == 'V', unit = 'V'; elseif q.type == 'I', unit = 'A'; end
        add(s2p, [q.name '_s'], [x-30 y+55 x-5 y+75], 'Unit', unit);
        add_line(model, [q.name '_w/1'], [q.name '_s/1']);
        a = ph([q.name '_s']);
        add_line(model, a.RConn(1), ctl, 'autorouting','on');
    end
end
% ground, solver
ybot = 130 + ceil(numel(net.els)/col)*170;
add([el 'Electrical Reference'], 'GND', [120 ybot 150 ybot+30]);
add(['nesl_utility/Solver' newline 'Configuration'], 'Solver_Config', [220 ybot 280 ybot+30]);
g = ph('GND');  s = ph('Solver_Config');
term{nn+1} = [g.LConn(1) term{nn+1} s.RConn(1)];
% probes
np = size(c.probes,1);
add('simulink/Signal Routing/Mux', 'Probe_Mux', [1300 100 1305 100+60*np], 'Inputs', num2str(np));
for k = 1:np
    y = 100 + (k-1)*80;  v = sprintf('V_%s', c.probes{k,1});
    add('fl_lib/Electrical/Electrical Sensors/Voltage Sensor', v, [1160 y 1200 y+40]);
    add(p2s, [v '_p'], [1230 y+10 1260 y+30], 'Unit','V');
    p = ph(v);  r = ph([v '_p']);
    add_line(model, p.RConn(1), r.LConn(1), 'autorouting','on');
    add_line(model, [v '_p/1'], sprintf('Probe_Mux/%d', k), 'autorouting','on');
    term{slot(net.pr(k,1))}(end+1) = p.LConn(1);
    term{slot(net.pr(k,2))}(end+1) = p.RConn(2);
end
add('simulink/Sinks/To Workspace', 'log', [1340 100 1400 130], 'VariableName','probes', 'SaveFormat','Timeseries');
add_line(model, 'Probe_Mux/1', 'log/1');
for n = 1:numel(term)
    for k = 2:numel(term{n})
        add_line(model, term{n}(1), term{n}(k), 'autorouting','on');
    end
end
save_system(model, fullfile(folder, [model '.slx']));
end
