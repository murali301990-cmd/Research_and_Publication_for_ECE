function K = model_kit()
%MODEL_KIT  Tools of the build scripts, from topic 2 on: K.sub, K.msk, K.b, K.port, K.sig, K.net, K.way, K.tags, K.one, K.dti, K.place_names, K.clear_way, K.out, K.colour.
%   The same tools as inside build_T01_AC_Mains_Input.m. Block paths come from docs/02_Simscape_Block_Map.md.
%     sub(system, name, position, colour)                         new subsystem
%     b(system, kind, name, x, y, 'Parameter', 'value', ...)      one block with its centre at x, y
%     port(system, name, side, x, y)                              electrical connection port
%     sig(system, {'from/1', 'to/1'; ...})                        signal lines
%     net(system, 'R1.L1', 'C1.R1', 'PORT')                       electrical lines
%     way(system, 'from/1', 'to/1', [x y; ...])                   one line with its corner points; 'block.R1' = electrical terminal
%     tags(system)                                                makes the tags wide enough for their text
%     msk(system, about, {name, prompt, unit, struct field; ...}) mask; every struct field moves into the mask
K = struct('sub', @sub, 'msk', @msk, 'b', @b, 'port', @port, 'sig', @sig, 'net', @net, 'way', @way, 'tags', @tags, 'one', @one, 'dti', @dti, 'place_names', @place_names, 'clear_way', @clear_way, 'out', @out_, 'colour', @colour);
end

function p = out_(h, k),  p = get_param(h.Outport(k), 'Position');  end

function p = sub(sys, name, pos, col)
p = [sys '/' name];  add_block('built-in/Subsystem', p, 'Position', pos, 'BackgroundColor', colour(col), 'ContentPreviewEnabled', 'off');
end

function msk(p, about, q)
% Mask of one subsystem. q: one row per parameter {name, prompt, unit, struct field}; a row with one text only starts a new group.
% The struct field moves into the mask, and every block inside uses the mask name instead. Nothing may be left over on either side.
[~, name] = fileparts(p);  m = Simulink.Mask.create(p);  m.Type = name;  m.Description = about;
tag = regexp(name, '^N\d', 'match', 'once');  if isempty(tag), tag = extractBefore([name '_'], '_'); end
m.Display = sprintf('disp(''%s'')', tag);  m.IconOpaque = 'opaque-with-ports';
if isempty(m.getDialogControl('DescGroupVar'))                        % the same start as in the Mask Editor
    h = m.addDialogControl('Type', 'group', 'Name', 'DescGroupVar', 'Prompt', '%<MaskType>');  h.addDialogControl('Type', 'text', 'Name', 'DescTextVar', 'Prompt', '%<MaskDescription>');
end
top = m.getDialogControl('ParameterGroupVar');  if isempty(top), top = m.addDialogControl('Type', 'group', 'Name', 'ParameterGroupVar', 'Prompt', 'Parameters'); end
g = 'ParameterGroupVar';  B = setdiff(find_system(p, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'Type', 'block'), {p});  used = false(size(q, 1), 1);
for i = 1:size(q, 1)
    if isempty(q{i,4}), g = sprintf('Group_%d', i);  used(i) = true;  top.addDialogControl('Type', 'group', 'Name', g, 'Prompt', q{i,1});  continue, end
    m.addParameter('Type', 'edit', 'Name', q{i,1}, 'Prompt', sprintf('%s (%s)', q{i,2}, q{i,3}), 'Value', q{i,4}, 'Evaluate', 'on', 'Container', g);
end
for k = 1:numel(B)
    d = get_param(B{k}, 'DialogParameters');  if isempty(d), continue, end
    for f = fieldnames(d)'
        try v = get_param(B{k}, f{1}); catch, continue, end
        if ~ischar(v), continue, end
        w = v;
        for i = find(~cellfun(@isempty, q(:,4)))'
            n = regexprep(w, ['(?<![\w.])' regexptranslate('escape', q{i,4}) '(?!\w)'], q{i,1});  used(i) = used(i) | ~strcmp(n, w);  w = n;
        end
        if ~strcmp(v, w), set_param(B{k}, f{1}, w); end
        assert(isempty(regexp(w, '(?<![\w.])(AcIn|Grid|Fe|Pfc|Bus|Iso|Dc|Up|Down|SimCtrl|Specs|Boost|Ctrl|DCDC)\.\w', 'once')), '%s, %s = %s is not in the mask', B{k}, f{1}, w);
    end
end
assert(all(used), '%s: mask parameter %s is not used inside', name, strjoin(q(~used, 1)', ', '));
end

function c = colour(n)
q = struct('red', [1 .62 .53], 'orange', [1 .80 .55], 'blue', [.70 .84 1], 'green', [.74 .91 .72], 'yellow', [1 .92 .50], 'cyan', [.68 .94 .95], 'grey', [.84 .86 .89]);
c = sprintf('[%.2f %.2f %.2f]', q.(n));
end

function b(sys, kind, name, x, y, varargin)
% One block with its centre at x, y. kind: library path, size and colour.
E = 'fl_lib/Electrical/';  NL = newline;
q = {'res', 'ee_lib/Passive/Resistor', 40 20 'orange';  'cap', 'ee_lib/Passive/Capacitor', 40 20 'orange';  'ind', 'ee_lib/Passive/Inductor', 50 20 'orange'; 'mutual', 'ee_lib/Passive/Transformers/Mutual Inductor', 50 60 'orange'
     'mov', 'ee_lib/Passive/Varistor', 40 20 'orange';  'fuse', 'ee_lib/Switches & Breakers/Fuse', 40 20 'orange';  'spst', 'ee_lib/Switches & Breakers/SPST Switch', 40 40 'orange';  'diode', ['ee_lib/Semiconductors &' NL 'Converters/Diode'], 30 30 'orange'
     'thy', ['ee_lib/Semiconductors &' NL 'Converters/Thyristor' NL '(Piecewise Linear)'], 40 40 'orange';  'fet', ['ee_lib/Semiconductors &' NL 'Converters/MOSFET' NL '(Ideal, Switching)'], 40 40 'orange';  'xfmr', 'fl_lib/Electrical/Electrical Elements/Ideal Transformer', 50 60 'orange'
     'cvs', [E 'Electrical Sources/Controlled Voltage' NL 'Source'], 40 40 'red';  'ccs', [E 'Electrical Sources/Controlled Current' NL 'Source'], 40 40 'red';  'gnd', [E 'Electrical Elements/Electrical Reference'], 30 30 'red'
     'vsens', [E 'Electrical Sensors/Voltage Sensor'], 40 40 'blue';  'isens', [E 'Electrical Sensors/Current Sensor'], 40 40 'blue'
     's2p', ['nesl_utility/Simulink-PS' NL 'Converter'], 20 20 'cyan';  'p2s', ['nesl_utility/PS-Simulink' NL 'Converter'], 20 20 'cyan';  'solver', ['nesl_utility/Solver' NL 'Configuration'], 50 30 'yellow'
     'clock', 'simulink/Sources/Clock', 20 20 'grey';  'sine', 'simulink/Sources/Sine Wave', 40 30 'red';  'step', 'simulink/Sources/Step', 30 30 'red';  'const', 'simulink/Sources/Constant', 40 24 'green'
     'lut', 'simulink/Lookup Tables/1-D Lookup Table', 40 30 'red';  'product', 'simulink/Math Operations/Product', 30 30 'green';  'pdd', 'simulink/Math Operations/Product', 30 50 'green';  'div', 'simulink/Math Operations/Divide', 30 40 'green'
     'sum', 'simulink/Math Operations/Add', 26 40 'green';  'gain', 'simulink/Math Operations/Gain', 44 30 'green';  'abs', 'simulink/Math Operations/Abs', 30 30 'grey';  'sqrt', 'simulink/Math Operations/Sqrt', 30 30 'blue'
     'tf', 'simulink/Continuous/Transfer Fcn', 70 36 'green';  'dti', 'simulink/Discrete/Discrete-Time Integrator', 44 44 'green';  'delay', 'simulink/Discrete/Unit Delay', 34 30 'grey';  'zoh', ['simulink/Discrete/Zero-Order' NL 'Hold'], 34 30 'blue'
     'fir', 'simulink/Discrete/Discrete FIR Filter', 60 36 'blue';  'quant', 'simulink/Discontinuities/Quantizer', 34 30 'blue';  'sat', 'simulink/Discontinuities/Saturation', 34 30 'grey';  'relay', 'simulink/Discontinuities/Relay', 40 30 'grey'
     'cmp', ['simulink/Logic and Bit' NL 'Operations/Compare' NL 'To Constant'], 62 30 'grey';  'and4', ['simulink/Logic and Bit' NL 'Operations/Logical' NL 'Operator'], 34 110 'grey';  'and2', ['simulink/Logic and Bit' NL 'Operations/Logical' NL 'Operator'], 30 36 'grey'
     'and3', ['simulink/Logic and Bit' NL 'Operations/Logical' NL 'Operator'], 30 60 'grey';  'not', ['simulink/Logic and Bit' NL 'Operations/Logical' NL 'Operator'], 30 24 'grey';  'ne', ['simulink/Logic and Bit' NL 'Operations/Relational' NL 'Operator'], 30 30 'grey';  'switch', 'simulink/Signal Routing/Switch', 34 60 'grey'
     'conv', 'simulink/Signal Attributes/Data Type Conversion', 34 24 'grey'
     'nlind', 'ee_lib/Passive/Nonlinear Inductor', 50 20 'orange';  'stair', ['simulink/Sources/Repeating' NL 'Sequence' NL 'Stair'], 44 30 'green';  'dfilt', 'simulink/Discrete/Discrete Filter', 60 36 'green';  'ndelay', 'simulink/Discrete/Delay', 34 30 'grey'
     'gt', ['simulink/Logic and Bit' NL 'Operations/Relational' NL 'Operator'], 30 30 'green';  'or2', ['simulink/Logic and Bit' NL 'Operations/Logical' NL 'Operator'], 30 36 'grey';  'exp', 'simulink/Math Operations/Math Function', 34 30 'blue'
     'min', 'simulink/Math Operations/MinMax', 30 40 'green';  'pulse', ['simulink/Sources/Pulse' NL 'Generator'], 40 30 'green';  'mux', 'simulink/Signal Routing/Mux', 6 40 'grey';  'demux', 'simulink/Signal Routing/Demux', 6 40 'grey';  'or4', ['simulink/Logic and Bit' NL 'Operations/Logical' NL 'Operator'], 30 90 'grey'
     'mod', 'simulink/Math Operations/Math Function', 34 40 'green';  'zdelay', 'simulink/Discrete/Delay', 46 30 'grey'
     'goto', 'simulink/Signal Routing/Goto', 66 20 'yellow';  'from', 'simulink/Signal Routing/From', 66 20 'yellow'
     'in', 'simulink/Sources/In1', 30 14 'white';  'out', 'simulink/Sinks/Out1', 30 14 'white';  'log', 'simulink/Sinks/To Workspace', 74 24 'grey';  'scope', 'simulink/Sinks/Scope', 50 220 'grey'};
for j = numel(varargin):-1:1, if iscell(varargin{j}) && mod(j, 2), varargin = [varargin(1:j-1) varargin{j} varargin(j+1:end)]; end, end      % a group of parameters in one cell
k = find(strcmp(q(:,1), kind), 1);  w = q{k,3}/2;  h = q{k,4}/2;  o = find(strcmp(varargin, 'Orientation'));
if ~isempty(o) && any(strcmp(varargin{o+1}, {'up', 'down'})), [w, h] = deal(h, w); end
p = [sys '/' name];  add_block(q{k,2}, p, 'Position', [x-w y-h x+w y+h]);
if ~strcmp(q{k,5}, 'white'), c = q{k,5}; if contains(name, 'Driver'), c = 'yellow'; end, set_param(p, 'BackgroundColor', colour(c)); end
switch kind
    case 'conv', set_param(p, 'OutDataTypeStr', 'double');
    case 'and4', set_param(p, 'Operator', 'AND', 'Inputs', '4', 'AllPortsSameDT', 'off');
    case 'and2', set_param(p, 'Operator', 'AND', 'Inputs', '2', 'AllPortsSameDT', 'off');
    case 'and3', set_param(p, 'Operator', 'AND', 'Inputs', '3', 'AllPortsSameDT', 'off');
    case 'not',  set_param(p, 'Operator', 'NOT', 'AllPortsSameDT', 'off');
    case 'ne',   set_param(p, 'Operator', '~=');
    case 'gt',   set_param(p, 'Operator', '>');
    case 'or2',  set_param(p, 'Operator', 'OR', 'Inputs', '2', 'AllPortsSameDT', 'off');
    case 'or4',  set_param(p, 'Operator', 'OR', 'Inputs', '4', 'AllPortsSameDT', 'off');
    case 'min',  set_param(p, 'Function', 'min', 'Inputs', '2');
    case 'mod',  set_param(p, 'Operator', 'mod');
    case 'pdd',  set_param(p, 'Inputs', '*//');
    case 'switch', set_param(p, 'Criteria', 'u2 ~= 0');
    case 'log',  set_param(p, 'SaveFormat', 'Timeseries', 'MaxDataPoints', 'inf');
    case 'lut',  set_param(p, 'ExtrapMethod', 'Clip');
end
for j = 1:2:numel(varargin), set_param(p, varargin{j}, varargin{j+1}); end
end

function one(sys, name, x, y),  b(sys, 'const', name, x, y, 'Value', '1', 'SampleTime', 'SimCtrl.Ts_ctrl', 'BackgroundColor', colour('grey'));  end
function dti(sys, name, x, y, r),  b(sys, 'dti', name, x, y, 'SampleTime', 'SimCtrl.Ts_ctrl', 'ExternalReset', r, 'BackgroundColor', colour('grey'));  end

function port(sys, name, side, x, y)
o = 'right';  if strcmp(side, 'Right'), o = 'left'; end
add_block('nesl_utility/Connection Port', [sys '/' name], 'Side', side, 'Orientation', o, 'Position', [x-15 y-7 x+15 y+7]);
end

function sig(sys, c)
% c: one row 'from', 'to' for each wire
for k = 1:size(c, 1), add_line(sys, c{k,1}, c{k,2}, 'autorouting', 'smart'); end
end

function net(sys, varargin)
% Joins all named terminals: 'block.L1' or the name of a connection port.
h = zeros(1, numel(varargin));
for k = 1:numel(varargin)
    t = strsplit(varargin{k}, '.');  ph = get_param([sys '/' t{1}], 'PortHandles');
    if isscalar(t), h(k) = [ph.LConn ph.RConn]; elseif t{2}(1) == 'L', h(k) = ph.LConn(str2double(t{2}(2:end))); else, h(k) = ph.RConn(str2double(t{2}(2:end))); end
end
for k = 2:numel(h), add_line(sys, h(k-1), h(k), 'autorouting', 'smart'); end
end

function way(sys, from, to, c)
q = {from, to};  z = zeros(2);
for k = 1:2
    t = strsplit(q{k}, {'/', '.'});  ph = get_param([sys '/' t{1}], 'PortHandles');
    if contains(q{k}, '/'), s = {'Outport', 'Inport'};  g = ph.(s{k});  n = str2double(t{2}); else, g = ph.([t{2}(1) 'Conn']);  n = str2double(t{2}(2:end)); end
    z(k, :) = get_param(g(n), 'Position');
end
if isscalar(c), c = [c z(1,2); c z(2,2)]; end                          % one number = the place of the vertical piece
add_line(sys, [z(1,:); c; z(2,:)]);
end

function tags(sys)
for t = {'Goto', 'From'}
    for g = find_system(sys, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'BlockType', t{1})'
        p = get_param(g{1}, 'Position');  w = max(p(3) - p(1), 7.4*numel(get_param(g{1}, 'GotoTag')) + 30);  if t{1}(1) == 'G', p(3) = p(1) + w; else, p(1) = p(3) - w; end, set_param(g{1}, 'Position', p);
    end
end
end

function place_names(mdl)
% Block names go where no wire and no other block is.
names = setdiff(find_system(mdl, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'Type', 'block'), {mdl});
S = zeros(0, 4);                                                       % all pieces of wire: x1 y1 x2 y2
for l = find_system(mdl, 'FindAll', 'on', 'LookUnderMasks', 'all', 'SearchDepth', 1, 'Type', 'line').'
    p = get_param(l, 'Points');  S = [S; p(1:end-1, :) p(2:end, :)]; %#ok<AGROW>
end
P = cell2mat(cellfun(@(b) get_param(b, 'Position'), names(:), 'UniformOutput', false));
for k = 1:numel(names)
    if strcmp(get_param(names{k}, 'ShowName'), 'off'), continue, end
    p = P(k, :);  w = 5.8*numel(get_param(names{k}, 'Name')) + 2;  h = 11;  cx = mean(p([1 3]));  cy = mean(p([2 4]));
    box = struct('bottom', [cx-w/2 p(4)+2 cx+w/2 p(4)+2+h], 'top', [cx-w/2 p(2)-2-h cx+w/2 p(2)-2], ...
                 'right', [p(3)+5 cy-h/2 p(3)+5+w cy+h/2], 'left', [p(1)-5-w cy-h/2 p(1)-5 cy+h/2]);
    try now_ = get_param(names{k}, 'NameLocation'); catch, continue, end
    if ~isfield(box, now_), now_ = 'bottom'; end
    cost = @(r) sum(max(S(:,1), S(:,3)) > r(1) & min(S(:,1), S(:,3)) < r(3) & max(S(:,2), S(:,4)) > r(2) & min(S(:,2), S(:,4)) < r(4)) ...
        + 2*sum(P(:,3) > r(1) & P(:,1) < r(3) & P(:,4) > r(2) & P(:,2) < r(4) & (1:size(P,1)).' ~= k);
    best = cost(box.(now_));  loc = now_;
    for s = {'bottom', 'top', 'right', 'left'}
        c = cost(box.(s{1}));  if c < best, best = c;  loc = s{1}; end
    end
    if ~strcmp(loc, now_), try set_param(names{k}, 'NameLocation', loc); catch, end, end
end
end

function clear_way(sys)                                                  % draws a wire again if it runs through a block (from topic 6 on); stops if two blocks touch each other
B = setdiff(find_system(sys, 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'SearchDepth', 1, 'Type', 'block'), {sys});  P = cell2mat(get_param(B, 'Position'));  H = cell2mat(get_param(B, 'Handle'));
for i = 1:numel(B), j = (1:numel(B))' > i & P(i,1) < P(:,3) & P(:,1) < P(i,3) & P(i,2) < P(:,4) & P(:,2) < P(i,4);  assert(~any(j), '%s touches %s', B{i}, strjoin(get_param(B(j), 'Name'), ', ')); end
bad = [];
for h = find_system(sys, 'FindAll', 'on', 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'SearchDepth', 1, 'Type', 'line')'
    q = get_param(h, 'Points');  own = ismember(H, [get_param(h, 'SrcBlockHandle'); get_param(h, 'DstBlockHandle')]);  e = 1 + 5*own;
    for k = 1:size(q, 1) - 1
        a = min(q(k:k+1, :));  c = max(q(k:k+1, :));
        if any(a(1) < P(:,3) - e & c(1) > P(:,1) + e & a(2) < P(:,4) - e & c(2) > P(:,2) + e & ~(own & size(q, 1) == 2)), bad(end+1) = h; end %#ok<AGROW>
    end
end
if ~isempty(bad), Simulink.BlockDiagram.routeLine(unique(bad)); end
end
