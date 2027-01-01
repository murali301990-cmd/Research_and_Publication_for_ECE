function trace_model(M, initFile, topicBlock, tag, only)
%TRACE_MODEL  Every block of every module, and what it does at one moment, for the block-by-block tables of the guide.
%   trace_model('T01_AC_Mains_Input', 'init_AC_Mains_Input', 'T01_AC_Mains_Input', 'T01')          all runs of trace_runs_T01.m
%   trace_model(..., 'blocks')   only the list of blocks          trace_model(..., 'P')   only run P
%   Writes beside this file: <tag>/model_blocks.json   name, library location and every field that differs from the library default
%                            <tag>/trace_<run>.json    output of every signal block, voltage and current of every part, at the moments of the run
%   The model is changed only in memory (signal logging) and never saved. Open PowerSupply.prj first.
here = fileparts(mfilename('fullpath'));  addpath(here);  if nargin < 5, only = ''; end
evalin('base', initFile);  load_system(M);  warning('off', 'all');
U = setdiff(find_system(M, 'SearchDepth', 1, 'BlockType', 'SubSystem'), {[M '/' topicBlock]});  T = [M '/' topicBlock];
if ~strcmp(topicBlock, 'T01_AC_Mains_Input'), U = setdiff(U, {[M '/T01_AC_Mains_Input']; [M '/UP_Utility_Grid']; [M '/T02_AC_DC_Front_End']; [M '/T03_PFC_Stage']; [M '/T04_High_Voltage_Bus']}); end           % finished topics have their own tables
big = any(strcmp(tag, {'T05', 'T06'}));  if big, U = setdiff(U, {[M '/DOWN_T06_T09_Converters']}); end                                                        % these models are near the limit of 1000 blocks: see below
U = [setdiff(find_system(T, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'BlockType', 'SubSystem'), {T}); U];
if isempty(only) || strcmp(only, 'blocks'), blocks(U, fullfile(here, tag)); end
if strcmp(only, 'blocks'), close_system(M, 0); return, end

if big, for q = find_system(M, 'LookUnderMasks', 'all', 'BlockType', 'ToWorkspace')', set_param(q{1}, 'Commented', 'on'); end, end         % every logged signal counts as a block, so the recorders are switched off in memory and the signals are logged in two equal runs
half = ones(1, numel(U));  if big, n = cellfun(@(u) numel(inside(u)), U);  [~, i] = sort(-n);  s = [0 0];  for k = i(:)', [~, g] = min(s);  half(k) = g;  s(g) = s(g) + n(k); end, end
for u = 1:numel(U)                                                      % log every signal
    for q = inside(U{u})'
        h = get_param(q{1}, 'PortHandles');  if big && any(strcmp(get_param(q{1}, 'BlockType'), {'ToWorkspace', 'Inport'})), continue, end
        for k = 1:numel(h.Outport), set_param(h.Outport(k), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', sprintf('%s__%s__%d', get_param(U{u}, 'Name'), get_param(q{1}, 'Name'), k), 'DataLoggingLimitDataPoints', 'on', 'DataLoggingMaxPoints', '12000'); end      % the end of the run is enough
    end
end
R = feval(['trace_runs_' tag]);  if ~isfield(R, 'dt'), [R.dt] = deal(1e-4); end                 % dt: distance of the two neighbours of a moment, for slopes
for r = R
    if ~isempty(only) && ~strcmp(only, r.name), continue, end
    in = Simulink.SimulationInput(M);  S = struct();
    for n = {'AcIn', 'Grid', 'Fe', 'Down', 'SimCtrl', 'Specs', 'Boost', 'Ctrl', 'Pfc', 'Bus', 'Iso', 'Up', 'Dc', 'DCDC'}, if evalin('base', sprintf('exist(''%s'', ''var'')', n{1})), S.(n{1}) = evalin('base', n{1}); end, end
    for i = 1:2:numel(r.set), n = strsplit(r.set{i}, '.');  S.(n{1}).(n{2}) = r.set{i+1}; end
    if isfield(S, 'Dc'), [S.SimCtrl, S.Pfc, S.Bus, S.Iso, S.Dc] = dc_steps(S.SimCtrl, S.Pfc, S.Bus, S.Iso, S.Dc); elseif isfield(S, 'Iso'), [S.SimCtrl, S.Pfc, S.Bus, S.Iso] = iso_steps(S.SimCtrl, S.Pfc, S.Bus, S.Iso); elseif isfield(S, 'Bus'), [S.SimCtrl, S.Pfc, S.Bus] = bus_steps(S.SimCtrl, S.Pfc, S.Bus); elseif isfield(S, 'Pfc'), [S.SimCtrl, S.Pfc] = pfc_steps(S.SimCtrl, S.Pfc); end
    for n = fieldnames(S)', in = in.setVariable(n{1}, S.(n{1})); end
    kind = 'none';  if r.parts, kind = 'all'; end
    in = in.setModelParameter('SimscapeLogType', kind, 'SimscapeLogLimitData', 'on', 'SimscapeLogDataHistory', 12000, 'SignalLogging', 'on', 'SignalLoggingName', 'logsout', 'SimscapeLogName', 'parts');
    tic;  if big, which_(U, half, 1); end,  o = sim(in);  assert(isempty(o.ErrorMessage), '%s', o.ErrorMessage);
    x = struct('run', r.name, 'about', r.about, 't', r.t, 'dt', r.dt, 'sig', struct('name', {}, 'y', {}), 'part', struct('name', {}, 'unit', {}, 'y', {}));
    L = o.logsout;
    for g = 1:1 + big
        if g == 2, which_(U, half, 2);  L = sim(in.setModelParameter('SimscapeLogType', 'none')).logsout; end
        for k = 1:L.numElements
            e = L.getElement(k);  d = e.Values.Data;
            if ~isvector(squeeze(d)) && ismatrix(d) && any(size(d, 2) == [2 4 8]), c = 'ABCDEFGH';  for j = 1:size(d, 2), x.sig(end+1) = struct('name', strrep(e.Name, '__1', [':' c(j) '__1']), 'y', at(e.Values.Time, d(:, j), r.t)); end             % two columns: rectifier A and B, or phase 1 and 2; four or eight: one for every switch
            else, x.sig(end+1) = struct('name', e.Name, 'y', at(e.Values.Time, d, r.t)); end
        end
    end
    if r.parts
        p = o.parts;  if ~strcmp(topicBlock, M) || isprop(p, topicBlock), top = p; end
        for u = 1:numel(U)
            w = strsplit(extractAfter(U{u}, [M '/']), '/');  n = top;
            for c = w, if isempty(n) || ~any(strcmp(fieldnames(n), c{1})), n = [];  break, end, n = n.(c{1}); end
            if ~isempty(n), x.part = walk(n, w{end}, r.t, x.part); end                      % a module of signals only has no parts
        end
    end
    f = fopen(fullfile(here, tag, ['trace_' r.name '.json']), 'w');  fwrite(f, jsonencode(x));  fclose(f);
    fprintf('%s: %.0f s, %d signals, %d part values\n', r.name, toc, numel(x.sig), numel(x.part));
end
close_system(M, 0);
end

function which_(U, half, g)                                                  % logs only the signals of one half of the modules
for u = 1:numel(U)
    for q = inside(U{u})', h = get_param(q{1}, 'PortHandles');  if any(strcmp(get_param(q{1}, 'BlockType'), {'ToWorkspace', 'Inport'})), continue, end, for k = 1:numel(h.Outport), set_param(h.Outport(k), 'DataLogging', onoff(half(u) == g)); end, end
end
end

function s = onoff(b),  s = 'off';  if b, s = 'on'; end, end

function L = inside(s),  L = setdiff(find_system(s, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'Type', 'block'), {s});  end

function y = at(t, d, tq)                                               % value that is valid at tq: the last one written, interpolated for continuous signals
d = double(squeeze(d));  d = d(:);  y = zeros(size(tq));
for k = 1:numel(tq)
    j = find(t <= tq(k) + 1e-12, 1, 'last');  if isempty(j), j = 1; end
    y(k) = d(j);
end
end

function P = walk(n, name, t, P)
for c = fieldnames(n)'
    try m = n.(c{1}); catch, continue, end
    if ~isa(m, 'simscape.logging.Node'), continue, end
    if strcmp(c{1}, 'SimulationStatistics'), continue, end
    s = m.series;  if s.points == 0, P = walk(m, [name '.' c{1}], t, P);  continue, end
    v = s.values;
    if size(v, 2) == 1 && s.points > 1, P(end+1) = struct('name', [name '.' c{1}], 'unit', char(string(s.unit)), 'y', at(s.time, v, t)); elseif size(v, 2) == 2, for k = 1:2, P(end+1) = struct('name', sprintf('%s.%s%d', name, c{1}, k), 'unit', char(string(s.unit)), 'y', at(s.time, v(:,k), t)); end, end %#ok<AGROW>
end
end

function blocks(U, out)
% Built-in blocks do not remember their library, so the paths are listed here and checked against the block type.
lib = {'Clock' 'simulink/Sources/Clock'; 'Sin' 'simulink/Sources/Sine Wave'; 'Step' 'simulink/Sources/Step'; 'Constant' 'simulink/Sources/Constant'; 'Lookup_n-D' 'simulink/Lookup Tables/1-D Lookup Table'; 'Product' 'simulink/Math Operations/Product'
       'Sum' 'simulink/Math Operations/Add'; 'Gain' 'simulink/Math Operations/Gain'; 'Abs' 'simulink/Math Operations/Abs'; 'Sqrt' 'simulink/Math Operations/Sqrt'; 'MinMax' 'simulink/Math Operations/MinMax'; 'DiscretePulseGenerator' ['simulink/Sources/Pulse' newline 'Generator']; 'Mux' 'simulink/Signal Routing/Mux'; 'Demux' 'simulink/Signal Routing/Demux'; 'Math' 'simulink/Math Operations/Math Function'; 'TransferFcn' 'simulink/Continuous/Transfer Fcn'; 'DiscreteIntegrator' 'simulink/Discrete/Discrete-Time Integrator'
       'UnitDelay' 'simulink/Discrete/Unit Delay'; 'Delay' 'simulink/Discrete/Delay'; 'DiscreteFilter' 'simulink/Discrete/Discrete Filter'; 'ZeroOrderHold' ['simulink/Discrete/Zero-Order' newline 'Hold']; 'DiscreteFir' 'simulink/Discrete/Discrete FIR Filter'; 'Quantizer' 'simulink/Discontinuities/Quantizer'; 'Saturate' 'simulink/Discontinuities/Saturation'
       'Relay' 'simulink/Discontinuities/Relay'; 'Logic' ['simulink/Logic and Bit' newline 'Operations/Logical' newline 'Operator']; 'RelationalOperator' ['simulink/Logic and Bit' newline 'Operations/Relational' newline 'Operator']; 'Switch' 'simulink/Signal Routing/Switch'
       'DataTypeConversion' 'simulink/Signal Attributes/Data Type Conversion'; 'Inport' 'simulink/Sources/In1'; 'Outport' 'simulink/Sinks/Out1'; 'ToWorkspace' 'simulink/Sinks/To Workspace'; 'From' 'simulink/Signal Routing/From'; 'Goto' 'simulink/Signal Routing/Goto'; 'PMIOPort' 'nesl_utility/Connection Port'};
for l = {'simulink', 'ee_lib', 'fl_lib', 'nesl_utility'}, load_system(l{1}); end
B = struct('sub', {}, 'name', {}, 'type', {}, 'lib', {}, 'x', {}, 'y', {}, 'fields', {});
for u = 1:numel(U)
    m = Simulink.Mask.get(U{u});  N = [{m.Parameters.Name}' {m.Parameters.Value}'];
    for q = inside(U{u})'
        ty = get_param(q{1}, 'BlockType');  p = get_param(q{1}, 'ReferenceBlock');
        if isempty(p), k = strcmp(lib(:,1), ty);  assert(any(k), 'no library path for %s (%s)', q{1}, ty);  p = lib{k,2};  assert(strcmp(get_param(p, 'BlockType'), ty)); end
        F = struct('param', {}, 'prompt', {}, 'value', {}, 'full', {}, 'number', {}, 'unit', {});  d = get_param(q{1}, 'DialogParameters');
        if ~isempty(d)
            for f = fieldnames(d)'
                if endsWith(f{1}, {'_conf', '_unit'}) || any(strcmp(f{1}, {'Port', 'Side', 'PortDimensions', 'ComponentPath', 'ComponentVariants', 'ComponentVariantNames', 'SourceFile', 'DisplayOption', 'auto_seed'})), continue, end
                try v = get_param(q{1}, f{1});  v0 = get_param(p, f{1}); catch, continue, end
                if ~ischar(v) || strcmp(v, v0), continue, end
                e = v;  isn = false;
                if ~strcmp(d.(f{1}).Type, 'enum'), for i = 1:size(N, 1), g = regexprep(e, ['(?<![\w.])' N{i,1} '(?!\w)'], N{i,2});  isn = isn | ~strcmp(g, e);  e = g; end, end
                num = [];  try num = evalin('base', e); catch, end,  if ~isnumeric(num) && ~islogical(num), num = []; end
                un = '';  try un = get_param(q{1}, [f{1} '_unit']); catch, end
                F(end+1) = struct('param', f{1}, 'prompt', d.(f{1}).Prompt, 'value', v, 'full', e, 'number', double(num), 'unit', un); %#ok<AGROW>
            end
        end
        z = get_param(q{1}, 'Position');
        B(end+1) = struct('sub', get_param(U{u}, 'Name'), 'name', get_param(q{1}, 'Name'), 'type', ty, 'lib', strrep(p, newline, ' '), 'x', mean(z([1 3])), 'y', mean(z([2 4])), 'fields', {num2cell(F)}); %#ok<AGROW>
    end
end
f = fopen(fullfile(out, 'model_blocks.json'), 'w');  fwrite(f, jsonencode(B));  fclose(f);  fprintf('%d blocks in %d modules\n', numel(B), numel(U));
end
