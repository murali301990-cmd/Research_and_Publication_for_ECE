function export_equations(M, initFile, topicBlock, tag, out)
%EXPORT_EQUATIONS  Every block, every setting and every wire of every module, for the mathematical specification of a topic (equation_kit.py).
%   export_equations('T01_AC_Mains_Input', 'init_AC_Mains_Input', 'T01_AC_Mains_Input', 'T01')
%   Writes <tag>/equations_net.json and <tag>/links.json (electrical connections between the modules) beside this file. The model is compiled to read the sample time of each block, and never saved.
here = fileparts(mfilename('fullpath'));  if nargin < 5, out = fullfile(here, tag); end
evalin('base', initFile);  load_system(M);  warning('off', 'all');  T = [M '/' topicBlock];
old = {'UP_Utility_Grid', 'T01_AC_Mains_Input', 'T02_AC_DC_Front_End', 'T03_PFC_Stage', 'T04_High_Voltage_Bus'};  if startsWith(topicBlock, 'T05'), old{end+1} = 'DOWN_T06_T09_Converters'; end      % finished topics have their own specification
U = setdiff(find_system(M, 'SearchDepth', 1, 'BlockType', 'SubSystem'), {T});
if ~strcmp(topicBlock, 'T01_AC_Mains_Input'), U = setdiff(U, strcat(M, '/', old(:))); end
U = [setdiff(find_system(T, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'BlockType', 'SubSystem'), {T}); U];
want = struct('DiscreteIntegrator', {{'IntegratorMethod', 'gainval', 'ExternalReset', 'InitialCondition', 'LimitOutput', 'UpperSaturationLimit', 'LowerSaturationLimit', 'SampleTime'}}, 'Relay', {{'OnSwitchValue', 'OffSwitchValue', 'OnOutputValue', 'OffOutputValue'}}, ...
    'UnitDelay', {{'InitialCondition', 'SampleTime'}}, 'DiscreteFir', {{'Coefficients', 'InitialStates'}}, 'TransferFcn', {{'Numerator', 'Denominator'}}, 'Saturate', {{'UpperLimit', 'LowerLimit'}}, 'Quantizer', {{'QuantizationInterval'}}, 'ZeroOrderHold', {{'SampleTime'}}, ...
    'Gain', {{'Gain'}}, 'MinMax', {{'Function', 'Inputs'}}, 'DiscretePulseGenerator', {{'PulseType', 'Amplitude', 'Period', 'PulseWidth', 'PhaseDelay', 'SampleTime'}}, 'Mux', {{'Inputs'}}, 'Demux', {{'Outputs'}}, 'Constant', {{'Value'}}, 'Math', {{'Operator'}}, 'Sum', {{'Inputs'}}, 'Product', {{'Inputs'}}, 'Logic', {{'Operator', 'Inputs'}}, 'RelationalOperator', {{'Operator'}}, 'Switch', {{'Criteria', 'Threshold'}}, 'Sin', {{'Amplitude', 'Bias', 'Frequency', 'Phase'}}, ...
    'Step', {{'Time', 'Before', 'After'}}, 'Lookup_nuD', {{'BreakpointsForDimension1', 'Table', 'ExtrapMethod', 'InterpMethod'}}, 'DataTypeConversion', {{'OutDataTypeStr'}}, 'DiscreteFilter', {{'Numerator', 'Denominator', 'InitialStates', 'SampleTime'}}, 'Delay', {{'DelayLength', 'InitialCondition', 'SampleTime'}}, 'Inport', {{'Port'}}, 'Outport', {{'Port'}}, 'ToWorkspace', {{'VariableName'}});
part = {'Nw', 'current_data', 'magnetic_flux_data', 'G_parasitic', 'i_L0', 'interpolation_option', 'x0_option', 'R', 'l', 'r', 'g', 'c', 'vc', 'i_L', 'L1', 'L2', 'k', 'n', 'Vf', 'Ron', 'Goff', 'Rds', 'Vth', 'diode_Vf', 'diode_Ron', 'diode_Goff', 'Vgt', 'Ih', 'Igt', 'R_closed', 'G_open', 'Threshold', 'I_rated', 'I2t', 'prm', 'vclamp', 'ron', 'roff', 'rseries', 'Unit', 'UseLocalSolver', 'LocalSolverChoice', 'LocalSolverSampleTime', 'FilteringAndDerivatives'};
feval(M, [], [], [], 'compile');  c = onCleanup(@() stop_(M));  R = struct('module', {}, 'path', {}, 'mask', {}, 'blocks', {}, 'wires', {}, 'nets', {});
for u = U'
    m = Simulink.Mask.get(u{1});  N = [{m.Parameters.Name}' {m.Parameters.Value}'];
    B = setdiff(find_system(u{1}, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'Type', 'block'), {u{1}});  B = B(~ismember(get_param(B, 'BlockType'), {'From', 'Goto'}));  L = struct('name', {}, 'type', {}, 'lib', {}, 'x', {}, 'y', {}, 'ts', {}, 'w', {}, 'par', {});  W = {};  G = {};
    for q = B'
        ty = get_param(q{1}, 'BlockType');  rf = strrep(get_param(q{1}, 'ReferenceBlock'), newline, ' ');  P = struct('param', {}, 'value', {}, 'full', {}, 'number', {}, 'unit', {});
        k = strrep(ty, '-', 'u');  if isfield(want, k), f = want.(k); elseif contains(rf, 'Compare To Constant'), f = {'relop', 'const'}; elseif contains(rf, 'Stair'), f = {'OutValues', 'tsamp'}; elseif startsWith(rf, {'ee_lib', 'fl_lib', 'nesl_utility'}), f = part; else, f = {}; end
        for g = f
            if endsWith(g{1}, {'_conf', '_unit'}) || contains(g{1}, {'Component', 'SourceFile', 'auto_seed', 'nominal', 'priority', 'PortDim', 'DisplayOption'}), continue, end
            try v = get_param(q{1}, g{1}); catch, continue, end
            if ~ischar(v), continue, end
            e = v;  for i = 1:size(N, 1), e = regexprep(e, ['(?<![\w.])' N{i,1} '(?!\w)'], N{i,2}); end
            num = [];  try num = evalin('base', e); catch, end,  if ~isnumeric(num) && ~islogical(num), num = []; end
            un = '';  try un = get_param(q{1}, [g{1} '_unit']); catch, end
            P(end+1) = struct('param', g{1}, 'value', v, 'full', e, 'number', double(num(:)'), 'unit', un); %#ok<AGROW>
        end
        ts = [];  try ts = get_param(q{1}, 'CompiledSampleTime'); catch, end,  if iscell(ts), ts = ts{1}; end,  wd = 1;  try q5 = get_param(q{1}, 'CompiledPortWidths');  if ~isempty(q5.Outport), wd = sum(q5.Outport); end, catch, end      % number of columns of the output
        z = get_param(q{1}, 'Position');  h = get_param(q{1}, 'PortHandles');  name = get_param(q{1}, 'Name');
        L(end+1) = struct('name', name, 'type', ty, 'lib', rf, 'x', mean(z([1 3])), 'y', mean(z([2 4])), 'ts', ts, 'w', wd, 'par', {num2cell(P)}); %#ok<AGROW>
        in = [h.Inport h.Enable h.Trigger h.Reset];
        for i = 1:numel(in)
            l = get_param(in(i), 'Line');  if l == -1, continue, end
            s = source(u{1}, get_param(l, 'SrcPortHandle'));  W{end+1} = {name, i, get_param(get_param(s, 'Parent'), 'Name'), get_param(s, 'PortNumber')}; %#ok<AGROW>
        end
        G = [G near(q{1}, name)]; %#ok<AGROW>
    end
    R(end+1) = struct('module', get_param(u{1}, 'Name'), 'path', u{1}, 'mask', {[{m.Parameters.Name}' {m.Parameters.Prompt}' {m.Parameters.Value}']}, 'blocks', {num2cell(L)}, 'wires', {W}, 'nets', {G}); %#ok<AGROW>
end
f = fopen(fullfile(out, 'links.json'), 'w');  fwrite(f, jsonencode([links(M) links(T)]));  fclose(f);
f = fopen(fullfile(out, 'equations_net.json'), 'w');  fwrite(f, jsonencode(R));  fclose(f);
n = {'Solver', 'SolverType', 'FixedStep', 'MaxStep', 'RelTol', 'AbsTol', 'ZeroCrossControl'};  for k = 1:numel(n), try n{2,k} = get_param(M, n{1,k}); catch, n{2,k} = ''; end, end,  f = fopen(fullfile(out, 'equations_solver.json'), 'w');  fwrite(f, jsonencode(struct(n{:})));  fclose(f);
fprintf('RESULT %s: %d modules, %d blocks\n', tag, numel(R), sum(arrayfun(@(r) numel(r.blocks), R)));
end

function s = source(sys, s)                                              % a wire that starts at a From tag really starts in front of the Goto tag with the same name
b = get_param(s, 'Parent');
if strcmp(get_param(b, 'BlockType'), 'From'), g = find_system(sys, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'BlockType', 'Goto', 'GotoTag', get_param(b, 'GotoTag'));  h = get_param(g{1}, 'PortHandles');  s = get_param(get_param(h.Inport, 'Line'), 'SrcPortHandle'); end
end

function n = near(b, name)                                               % for every connection port of block b: the terminals it is wired to, also over branches
n = {};  C = get_param(b, 'PortConnectivity');
for c = C(contains({C.Type}, 'Conn'))'
    t = {[name '.' regexprep(c.Type, 'Conn', '')]};  D = c.DstPort(:)';
    for h = D(D > 0)
        d = get_param(h, 'Parent');  ph = get_param(d, 'PortHandles');  k = find(ph.LConn == h);  s = 'L';  if isempty(k), k = find(ph.RConn == h);  s = 'R'; end
        t{end+1} = sprintf('%s.%s%d', get_param(d, 'Name'), s, k); %#ok<AGROW>
    end
    n{end+1} = t; %#ok<AGROW>
end
end

function G = links(s)                                                    % electrical nets between the subsystems of s, by the names of their ports
G = {};  B = setdiff(find_system(s, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'Type', 'block'), {s});
for b = B', for q = near(b{1}, get_param(b{1}, 'Name')), t = cellfun(@(x) port(s, x), q{1}, 'UniformOutput', false);  if numel(t) > 1, G{end+1} = t; end, end, end %#ok<AGROW>
end

function n = port(s, x)                                                  % N1_Boost_CCM.L1 -> N1_Boost_CCM.RECT; the port RECT of s itself -> <name of s>.RECT
i = find(x == '.', 1, 'last');  b = [s '/' x(1:i-1)];  n = x;
if strcmp(get_param(b, 'BlockType'), 'PMIOPort'), n = [get_param(s, 'Name') '.' x(1:i-1)];
elseif strcmp(get_param(b, 'BlockType'), 'SubSystem') && isempty(get_param(b, 'ReferenceBlock'))
    p = find_system(b, 'LookUnderMasks', 'all', 'FollowLinks', 'on', 'SearchDepth', 1, 'BlockType', 'PMIOPort');  sd = 'Left';  if x(i+1) == 'R', sd = 'Right'; end
    p = p(strcmp(get_param(p, 'Side'), sd));  [~, k] = sort(str2double(get_param(p, 'Port')));  n = [x(1:i) get_param(p{k(str2double(x(i+2:end)))}, 'Name')];
end
end

function stop_(M),  try feval(M, [], [], [], 'term'); catch, end,  close_system(M, 0);  end
