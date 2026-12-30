function export_model(M, initFile, topicBlock, tag, out)
%EXPORT_MODEL  Pictures and block settings of a finished topic model, for the guide builder.
%   export_model('T01_AC_Mains_Input', 'init_AC_Mains_Input', 'T01_AC_Mains_Input', 'T01', tempname)
%   Writes one raw .svg per subsystem to the folder out, and <tag>/model_settings.json and <tag>/model_values.json beside this file.
%   Then run:  python -X utf8 clean_svg.py <out> <tag>    and    python -X utf8 build_<tag>.py
%   Open PowerSupply.prj first, so that the model and its init script are on the path.
here = fileparts(mfilename('fullpath'));  if ~isfolder(out), mkdir(out); end
if ~isfolder(fullfile(here, tag)), mkdir(fullfile(here, tag)); end
evalin('base', initFile);  load_system(M);  T = [M '/' topicBlock];
q = {M, 'top'; T, lower(tag)};
n = setdiff(find_system(M, 'SearchDepth', 1, 'BlockType', 'SubSystem'), {T});
for k = 1:numel(n), q(end+1, :) = {n{k}, lower(extractBefore(get_param(n{k}, 'Name'), '_'))}; end %#ok<AGROW>
n = setdiff(find_system(T, 'SearchDepth', 1, 'BlockType', 'SubSystem'), {T});
for k = 1:numel(n), q(end+1, :) = {n{k}, lower(extractBefore(get_param(n{k}, 'Name'), '_'))}; end %#ok<AGROW>
for k = 1:size(q, 1), open_system(q{k,1}, 'force');  picture_of(q{k,1}, fullfile(out, q{k,2})); end
close_system(M, 0);  load_system(M);                               % forget the changes that were only for the pictures

% every block setting that refers to a field of a workspace struct, with its label in the block dialog
v = evalin('base', 'whos');  s = {v(strcmp({v.class}, 'struct')).name};  pat = ['(?<![\w.])(' strjoin(s, '|') ')\.\w'];
L = find_system(M, 'LookUnderMasks', 'functional', 'Type', 'block');  w = struct('block', {}, 'param', {}, 'prompt', {}, 'value', {});
for k = 1:numel(L)
    d = get_param(L{k}, 'DialogParameters');  if isempty(d), continue, end
    for f = fieldnames(d)'
        if endsWith(f{1}, '_conf'), continue, end
        try c = get_param(L{k}, f{1}); catch, continue, end
        if ischar(c) && ~isempty(regexp(c, pat, 'once')), w(end+1) = struct('block', L{k}, 'param', f{1}, 'prompt', d.(f{1}).Prompt, 'value', c); end %#ok<AGROW>
    end
end
x = struct();  for k = 1:numel(s), y = evalin('base', s{k});  if isscalar(y), x.(s{k}) = y; end, end
put(fullfile(here, tag, 'model_settings.json'), w);  put(fullfile(here, tag, 'model_values.json'), x);
fprintf('%d pictures, %d linked settings\n', size(q, 1), numel(w));  close_system(M, 0);
end

function put(file, data),  f = fopen(file, 'w');  fwrite(f, jsonencode(data));  fclose(f);  end
