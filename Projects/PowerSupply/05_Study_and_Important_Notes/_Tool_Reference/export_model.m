function export_model(M, initFile, topicBlock, tag, out)
%EXPORT_MODEL  Pictures and block settings of a finished topic model, for the guide builder.
%   export_model('T01_AC_Mains_Input', 'init_AC_Mains_Input', 'T01_AC_Mains_Input', 'T01', tempname)
%   Writes one raw .svg per subsystem to the folder out, and <tag>/model_settings.json, model_masks.json and model_values.json beside this file.
%   Then run:  python -X utf8 clean_svg.py <out> <tag>    and    python -X utf8 build_<tag>.py
%   Open PowerSupply.prj first, so that the model and its init script are on the path.
here = fileparts(mfilename('fullpath'));  if ~isfolder(out), mkdir(out); end
if ~isfolder(fullfile(here, tag)), mkdir(fullfile(here, tag)); end
evalin('base', initFile);  load_system(M);  T = [M '/' topicBlock];
q = {M, 'top'; T, lower(tag)};
n = setdiff(find_system(M, 'SearchDepth', 1, 'BlockType', 'SubSystem'), {T});
for k = 1:numel(n), w = lower(extractBefore(get_param(n{k}, 'Name'), '_'));  if any(strcmp(q(:, 2), w)), w = [w '2']; end, q(end+1, :) = {n{k}, w}; end %#ok<AGROW>
n = setdiff(find_system(T, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'BlockType', 'SubSystem'), {T});
for k = 1:numel(n), q(end+1, :) = {n{k}, lower(extractBefore(get_param(n{k}, 'Name'), '_'))}; end %#ok<AGROW>
for k = 1:size(q, 1), open_system(q{k,1}, 'force');  picture_of(q{k,1}, fullfile(out, q{k,2})); end
close_system(M, 0);  load_system(M);                               % forget the changes that were only for the pictures

% every mask, and every block setting that refers to a field of a workspace struct, directly or through the mask of its subsystem
v = evalin('base', 'whos');  s = {v(strcmp({v.class}, 'struct')).name};  pat = ['(?<![\w.])(' strjoin(s, '|') ')\.\w'];
U = [{M; T}; q(3:end, 1)];  w = struct('block', {}, 'param', {}, 'prompt', {}, 'value', {}, 'mask', {});  K = struct('sub', {}, 'about', {}, 'group', {}, 'prompt', {}, 'name', {}, 'value', {}, 'number', {});
for u = 1:numel(U)
    N = {};  m = [];  if u > 2, m = Simulink.Mask.get(U{u}); end
    if ~isempty(m)
        for a = m.Parameters
            g = m.getDialogControl(a.Container);  N(end+1, :) = {a.Name, a.Value}; %#ok<AGROW>
            K(end+1) = struct('sub', get_param(U{u}, 'Name'), 'about', m.Description, 'group', g.Prompt, 'prompt', a.Prompt, 'name', a.Name, 'value', a.Value, 'number', evalin('base', a.Value)); %#ok<AGROW>
        end
    end
    L = setdiff(find_system(U{u}, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'Type', 'block'), [U(u); q(2:end, 1)]);
    for k = 1:numel(L)
        d = get_param(L{k}, 'DialogParameters');  if isempty(d), continue, end
        for f = fieldnames(d)'
            if endsWith(f{1}, '_conf'), continue, end
            try c = get_param(L{k}, f{1}); catch, continue, end
            if ~ischar(c), continue, end
            e = c;  via = {};
            if ~strcmp(d.(f{1}).Type, 'enum')
                for i = 1:size(N, 1), n = regexprep(e, ['(?<![\w.])' N{i,1} '(?!\w)'], N{i,2});  if ~strcmp(n, e), via{end+1} = N{i,1}; end, e = n; end %#ok<AGROW>
            end
            if ~isempty(regexp(e, pat, 'once')), w(end+1) = struct('block', L{k}, 'param', f{1}, 'prompt', d.(f{1}).Prompt, 'value', e, 'mask', strjoin(via, ',')); end %#ok<AGROW>
        end
    end
end
x = struct();  for k = 1:numel(s), y = evalin('base', s{k});  if isscalar(y), x.(s{k}) = y; end, end
put(fullfile(here, tag, 'model_masks.json'), K);  put(fullfile(here, tag, 'model_settings.json'), w);  put(fullfile(here, tag, 'model_values.json'), x);
fprintf('%d pictures, %d linked settings, %d mask parameters\n', size(q, 1), numel(w), numel(K));  close_system(M, 0);
end

function put(file, data),  f = fopen(file, 'w');  fwrite(f, jsonencode(data));  fclose(f);  end
