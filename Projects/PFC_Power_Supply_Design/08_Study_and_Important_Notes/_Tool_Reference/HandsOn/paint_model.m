function paint_model(mdl, base)
%PAINT_MODEL  Draw a model as base.svg (vectors, sharp at every size). base.json holds the place of every block.
%   Make a model easy to read in a picture: a colour for every kind of block (block_colors.json),
%   names where no wire crosses them, empty displays, no antenna signs. Only the look changes, never a value.
kinds = jsondecode(fileread(fullfile(fileparts(mfilename('fullpath')), 'block_colors.json')));
rgb = @(h) sprintf('[%.4f, %.4f, %.4f]', sscanf(h(2:end), '%2x')/255);
names = setdiff(find_system(mdl, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'Type', 'block'), {mdl});
for k = 1:numel(names)
    b = names{k};
    lib = get_param(b, 'ReferenceBlock');
    if isempty(lib), lib = get_param(b, 'AncestorBlock'); end
    if isempty(lib), lib = ['built-in/' get_param(b, 'BlockType')]; end
    lib = regexprep(lib, '\s+', ' ');
    if ~isempty(regexp(lib, 'Reference$|Solver Configuration|Mux$|Demux$|port$', 'once')), continue, end
    j = find(arrayfun(@(q) ~isempty(regexp(lib, q.match, 'once')), kinds), 1);
    if isempty(j), fprintf('no colour for %s (%s)\n', b, lib); continue, end
    set_param(b, 'BackgroundColor', rgb(kinds(j).fill), 'ForegroundColor', rgb(kinds(j).line));
end
if strcmp(bdroot(mdl), mdl), try set_param(mdl, 'SimulationCommand', 'update'); catch, end, end      % empties the displays
print(['-s' mdl], '-dsvg', [base '_0.svg']);                           % the frame to which the crop values of the guides belong
place_names(mdl, names);
print(['-s' mdl], '-dsvg', [base '.svg']);
out = struct('name', {}, 'pos', {}, 'label', {});
for k = 1:numel(names)
    loc = 'none';  if strcmp(get_param(names{k}, 'ShowName'), 'on'), try loc = get_param(names{k}, 'NameLocation'); catch, end, end
    out(k) = struct('name', strrep(get_param(names{k}, 'Name'), newline, ' '), 'pos', get_param(names{k}, 'Position'), 'label', loc);
end
f = fopen([base '.json'], 'w', 'n', 'UTF-8');  fwrite(f, unicode2native(jsonencode(out), 'UTF-8'));  fclose(f);
end

function place_names(mdl, names)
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
