function ok = check_chapter(ch, step)
%CHECK_CHAPTER  Compares your own model with the finished model of a step: blocks, values, wires, mask, run time.
%   check_chapter(1, 3)   checks chapter 1, step 3. Click in your model first. Nothing in your model is changed.
here = fileparts(mfilename('fullpath'));   f = dir(fullfile(here, sprintf('Ch%02d_*', ch), 'models', sprintf('ch%02d_step%d.slx', ch, step)));
assert(~isempty(f), 'There is no finished model for chapter %d, step %d.', ch, step);
load_system('simulink');  load_system('ee_lib');  load_system('fl_lib');  load_system('nesl_utility');
[~, ref] = fileparts(f(1).name);   mine = '';
if ~isempty(gcs), mine = bdroot(gcs); end
if isempty(mine) || strcmp(get_param(mine, 'BlockDiagramType'), 'library') || strcmp(mine, 'simulink')
    q = find_system('type', 'block_diagram', 'BlockDiagramType', 'model', 'Open', 'on');   q = q(~startsWith(q, 'ch0'));
    assert(isscalar(q), 'Click once in your own model, then type the command again.');   mine = q{1};
end
was = bdIsLoaded(ref);   if ~was, load_system(fullfile(f(1).folder, f(1).name)); end
undo = onCleanup(@() done(ref, was)); %#ok<NASGU>
fprintf('\nYour model %s, compared with chapter %d, step %d\n', mine, ch, step);
err = level(mine, ref);
sub = find_system(ref, 'SearchDepth', 1, 'Mask', 'on', 'BlockType', 'SubSystem', 'ReferenceBlock', '');
for k = 1:numel(sub)
    b = [mine '/' get_param(sub{k}, 'Name')];
    if getSimulinkBlockHandle(b) > 0, err = [err, maskrows(b, sub{k}), level(b, sub{k})]; end %#ok<AGROW>
end
for q = {'StopTime', 'Stop time'; 'Solver', 'Solver'; 'MaxStep', 'Max step size'; 'RelTol', 'Relative tolerance'}'
    if ~same(get_param(mine, q{1}), get_param(ref, q{1})), err(end+1) = sprintf('Run time (Ctrl+E, Solver): %s is %s, set it to %s', q{2}, get_param(mine, q{1}), get_param(ref, q{1})); end %#ok<AGROW>
end
ok = isempty(err);
if ok, fprintf('  Everything is right: all blocks, values and wires.\n'); else
    fprintf('  %d to correct:\n', numel(err));   for k = 1:numel(err), fprintf('  %2d. %s\n', k, err(k)); end
end
if ~nargout, clear ok, end
end

function done(ref, was), if ~was && bdIsLoaded(ref), close_system(ref, 0); end, end
function s = clean(b), s = strtrim(regexprep(get_param(b, 'Name'), '\s+', ' ')); end
function s = lib(b), s = get_param(b, 'ReferenceBlock'); if isempty(s), s = get_param(b, 'BlockType'); end, s = regexprep(s, '\s+', ' '); end
function q = blocks(s)
q = find_system(s, 'SearchDepth', 1, 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'IncludeCommented', 'on', 'Type', 'block');   q = q(~strcmp(q, s));
end
function y = islabel(b), y = endsWith(lib(b), 'Connection Label') || strcmp(get_param(b, 'BlockType'), 'ConnectionLabel'); end

function err = level(mine, ref)
% Compares one level of the model
err = strings(1, 0);   R = blocks(ref);   M = blocks(mine);   R = R(~cellfun(@islabel, R));   lab = cellfun(@islabel, M);   Mn = M(~lab);   used = false(size(Mn));   pair = cell(size(R));
nm = cellfun(@clean, Mn, 'UniformOutput', false);   lm = cellfun(@lib, Mn, 'UniformOutput', false);
for k = 1:numel(R), j = find(strcmpi(nm, clean(R{k})) & ~used, 1);   if ~isempty(j), pair{k} = Mn{j};   used(j) = true; end, end
for k = find(cellfun(@isempty, pair))'                                         % another name, but the only one of its kind
    j = find(strcmp(lm, lib(R{k})) & ~used);   more = sum(cellfun(@isempty, pair) & strcmp(cellfun(@lib, R, 'UniformOutput', false), lib(R{k})));
    if isscalar(j) && more == 1, pair{k} = Mn{j};   used(j) = true;
        if ~any(strcmp(get_param(R{k}, 'BlockType'), {'Outport', 'Scope'})) && ~contains(lib(R{k}), {'Solver', 'Reference'}), err(end+1) = sprintf('Name: "%s" should be called "%s"', clean(Mn{j}), clean(R{k})); end %#ok<AGROW>
    else, err(end+1) = sprintf('Block missing: %s  (%s)', clean(R{k}), regexprep(lib(R{k}), '^.*/', '')); end %#ok<AGROW>
end
for k = 1:numel(R)
    if isempty(pair{k}), continue, end
    if ~strcmp(lib(R{k}), lib(pair{k})), err(end+1) = sprintf('%s is a "%s" and must be a "%s"', clean(pair{k}), regexprep(lib(pair{k}), '^.*/', ''), regexprep(lib(R{k}), '^.*/', '')); continue, end %#ok<AGROW>
    if ~strcmp(get_param(pair{k}, 'Commented'), 'off'), err(end+1) = sprintf('%s is commented out: right-click it and choose Uncomment', clean(R{k})); end %#ok<AGROW>
    if any(strcmp(get_param(R{k}, 'BlockType'), {'Scope', 'Outport', 'SubSystem'})) && isempty(get_param(R{k}, 'ReferenceBlock')), continue, end
    d = get_param(R{k}, 'DialogParameters');   if ~isstruct(d), continue, end
    for p = fieldnames(d)'
        if endsWith(p{1}, {'_unit', '_conf'}) || any(strcmp(p{1}, {'SampleTime', 'ComponentPath', 'ComponentVariants', 'SourceFile', 'IconShape', 'TagVisibility'})), continue, end
        try a = get_param(pair{k}, p{1});   b = get_param(R{k}, p{1}); catch, continue, end
        if ~ischar(b), continue, end
        u = '';   try u = get_param(R{k}, [p{1} '_unit']);   v = get_param(pair{k}, [p{1} '_unit']); catch, v = ''; end
        if ~same(a, b, v, u), err(end+1) = sprintf('%s: %s is %s %s, type %s %s', clean(R{k}), strtrim(erase(d.(p{1}).Prompt, ':')), a, v, b, char(repmat(string(u), 1, ~isempty(str2num(b))))); end %#ok<AGROW>
    end
end
% Wires: every pin belongs to a net. Label blocks with the same text join two nets.
nr = nets(blocks(ref), containers.Map());   ren = containers.Map();
for k = 1:numel(R), if ~isempty(pair{k}), ren(pair{k}) = clean(R{k}); end, end
nu = nets(M, ren);   keys_ = nr.keys;   keys_ = keys_(cellfun(@(x) nu.isKey(x), keys_));
for k = 1:numel(R)                                                              % resistors and capacitors may stand upside down
    if isempty(pair{k}) || isempty(regexp(lib(R{k}), '/(Resistor|Capacitor|Inductor)$', 'once')), continue, end
    a = [clean(R{k}) '|LConn1'];   b = [clean(R{k}) '|RConn1'];   if ~(nu.isKey(a) && nu.isKey(b)), continue, end
    before = wrong(nr, nu, keys_);   t = nu(a);   nu(a) = nu(b);   nu(b) = t;   if wrong(nr, nu, keys_) >= before, t = nu(a);   nu(a) = nu(b);   nu(b) = t; end
end
for g = unique(cell2mat(nr.values(keys_)))
    in = keys_(cell2mat(nr.values(keys_)) == g);   id = cell2mat(nu.values(in));   if numel(in) < 2, continue, end
    main = mode(id);
    for x = in(id ~= main), y = in(find(id == main & ~strcmp(in, x{1}), 1));   if isempty(y), y = in(find(~strcmp(in, x{1}), 1)); end
        err(end+1) = sprintf('Wire: %s must be connected with %s', pin(x{1}, R), pin(y{1}, R)); end %#ok<AGROW>
end
for g = unique(cell2mat(nu.values(keys_)))
    in = keys_(cell2mat(nu.values(keys_)) == g);   id = cell2mat(nr.values(in));   u = unique(id);
    if numel(u) > 1
        n_ = arrayfun(@(x) sum(id == x), u);   [~, o] = sort(n_, 'descend');   x = in(id == u(o(1)));
        for j = o(2:end), y = in(id == u(j));   if n_(j) > 1 || n_(o(1)) == 1, err(end+1) = sprintf('Short circuit: %s and %s are on the same wire, but must be separate', pin(x{1}, R), pin(y{1}, R)); end, end %#ok<AGROW>
    end
end
want = labels(blocks(ref));   have = labels(M);
for t = setdiff(have, want), err(end+1) = sprintf('Label text "%s" does not exist in this chapter. The texts are: %s', t, strjoin(want, ', ')); end %#ok<AGROW>
end

function t = labels(q), t = strings(1, 0);   for k = 1:numel(q), if islabel(q{k}), t(end+1) = string(get_param(q{k}, 'Label')); end, end, t = unique(t); end %#ok<AGROW>
function n = wrong(a, b, k)
x = cell2mat(a.values(k));   y = cell2mat(b.values(k));   n = sum((x == x') ~= (y == y'), 'all');
end
function s = pin(key, R)
c = strsplit(key, '|');   b = R{strcmp(cellfun(@clean, R, 'UniformOutput', false), c{1})};   l = regexprep(lib(b), '^.*/', '');   t = c{2};
T = {'Diode', 'LConn1', 'anode'; 'Diode', 'RConn1', 'cathode'; 'Voltage Sensor', 'LConn1', '+'; 'Voltage Sensor', 'RConn1', 'V'; 'Voltage Sensor', 'RConn2', '-'; 'Current Sensor', 'LConn1', '+'; 'Current Sensor', 'RConn1', 'I'; 'Current Sensor', 'RConn2', '-'; ...
     'Controlled Voltage Source', 'LConn1', '+'; 'Controlled Voltage Source', 'RConn1', 'control input'; 'Controlled Voltage Source', 'RConn2', '-'; 'Resistor', 'LConn1', '+'; 'Resistor', 'RConn1', '-'; 'Capacitor', 'LConn1', '+'; 'Capacitor', 'RConn1', '-'};
j = find(strcmp(T(:,1), l) & strcmp(T(:,2), t), 1);
if ~isempty(j), t = [' (' T{j,3} ')']; elseif startsWith(t, 'In'), t = [' input ' t(3:end)]; elseif startsWith(t, 'Out'), t = ' output'; else, t = ''; end
s = [c{1} t];
end
function n = nets(q, ren)
% Map "block|port" -> number of the net
H = [];   K = {};
for k = 1:numel(q)
    ph = get_param(q{k}, 'PortHandles');   c = clean(q{k});   if ren.isKey(q{k}), c = ren(q{k}); elseif ren.Count && ~islabel(q{k}), c = ['?' c]; end
    if islabel(q{k}), c = ['#' get_param(q{k}, 'Label')]; end
    for t = {'LConn', 'RConn', 'Inport', 'Outport'; 'LConn', 'RConn', 'In', 'Out'}, for j = 1:numel(ph.(t{1})), H(end+1) = ph.(t{1})(j);   K{end+1} = sprintf('%s|%s%d', c, t{2}, j); end, end %#ok<AGROW>
end
id = 1:numel(H);
for k = 1:numel(q)
    ph = get_param(q{k}, 'PortHandles');   pc = get_param(q{k}, 'PortConnectivity');   own = [ph.Inport ph.Outport ph.Enable ph.Trigger ph.State ph.LConn ph.RConn];
    for j = 1:min(numel(pc), numel(own)), for h = [pc(j).SrcPort, pc(j).DstPort], id = join(id, find(H == own(j), 1), find(H == h, 1)); end, end
end
for t = unique(K(startsWith(K, '#'))), j = find(strcmp(K, t{1}));   for m = j(2:end), id = join(id, j(1), m); end, end
n = containers.Map('KeyType', 'char', 'ValueType', 'double');   for k = find(~startsWith(K, '#')), n(K{k}) = id(k); end
end
function id = join(id, a, b), if ~isempty(a) && ~isempty(b), id(id == id(b)) = id(a); end, end
function y = same(a, b, ua, ub)
% The same text, or the same number within 0.5 %
if nargin < 4, ua = '';   ub = ''; end
y = strcmp(erase(a, ' '), erase(b, ' ')) && strcmp(ua, ub);   if y, return, end
x = str2num(a);   z = str2num(b); %#ok<ST2NM>
if isempty(x) || isempty(z) || ~isequal(size(x), size(z)), return, end
if ~strcmp(ua, ub), try x = value(simscape.Value(x, ua), ub); catch, return, end, end
y = all(abs(x - z) <= 0.005*abs(z) + eps, 'all');
end
function err = maskrows(a, b)
err = strings(1, 0);   m = Simulink.Mask.get(a);   r = Simulink.Mask.get(b);
if isempty(m), err = "The block has no mask yet: click it and press Ctrl+M"; return, end
have = strings(1, 0);   if ~isempty(m.Parameters), have = string({m.Parameters.Name}); end
for p = r.Parameters, if ~any(have == p.Name), err(end+1) = sprintf('Mask: the row with the name %s is missing', p.Name); elseif ~same(get_param(a, p.Name), p.Value), err(end+1) = sprintf('Mask: %s is %s, type %s', p.Name, get_param(a, p.Name), p.Value); end, end %#ok<AGROW>
end
