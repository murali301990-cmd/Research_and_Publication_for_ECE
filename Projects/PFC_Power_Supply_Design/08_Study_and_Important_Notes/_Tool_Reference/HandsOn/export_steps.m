function export_steps(script, outdir, draw_only)
%EXPORT_STEPS  Run a tested ..._HandsOn.m step by step and save what the PDF guide needs.
%   run_output.txt : what each step printed          design.json : blocks, settings and wires per step
%   mN.png         : picture of the model after step N
%   draw_only = true is a quick test: every run lasts only 0.5 ms, so the printed numbers mean nothing.
if nargin < 3, draw_only = false; end
addpath(fileparts(script));
src = strrep(fileread(script), sprintf('\r\n'), newline);
cut = [regexp(src, '(?m)^%% Step \d+', 'start'), numel(src) + 1];
log_ = '';  design = {};
warning('off', 'all');
setappdata(0, 'wires', cell(0, 2));
for q_ = 1:numel(cut) - 1
    sec = src(cut(q_):cut(q_+1)-1);
    n_ = sscanf(sec, '%%%% Step %d');
    if draw_only, sec = regexprep(sec, '''StopTime'', ''[\d.]+''', '''StopTime'', ''0.0005'''); end
    txt = regexprep(evalc(sec), '</?strong>', '');
    if n_ == 1, wire = @(a, b) record(mdl, a, b); end
    log_ = [log_ sprintf('######## %s\n', strtok(sec, newline)) txt newline]; %#ok<AGROW>
    fprintf('step %d\n%s', n_, txt);
    if n_ >= 1
        design{end+1} = snapshot(mdl, n_); %#ok<AGROW>
        setappdata(0, 'wires', cell(0, 2));
        print(['-s' mdl], '-dpng', '-r160', fullfile(outdir, sprintf('m%d.png', n_)));
    end
    if ~draw_only && exist('step_figure', 'file')
        s_ = struct();
        for v_ = {'out', 'H', 'Tl', 'out_step', 'out_nervous', 'lims', 'out_ovp', 'out_late', 'g1'}
            if exist(v_{1}, 'var'), s_.(v_{1}) = eval(v_{1}); end
        end
        step_figure(n_, s_, outdir);
    end
end
if ~draw_only
    f = fopen(fullfile(outdir, 'run_output.txt'), 'w', 'n', 'UTF-8');  fwrite(f, unicode2native(log_, 'UTF-8'));  fclose(f);
end
f = fopen(fullfile(outdir, 'design.json'), 'w', 'n', 'UTF-8');
fwrite(f, unicode2native(jsonencode(design), 'UTF-8'));  fclose(f);
end

function h = record(mdl, a, b)
w = getappdata(0, 'wires');  w(end+1, :) = {a, b};  setappdata(0, 'wires', w);
h = add_line(mdl, a, b, 'autorouting', 'smart');
end

function s = snapshot(mdl, n)
w = getappdata(0, 'wires');
names = find_system(mdl, 'SearchDepth', 1, 'Type', 'block');
s = struct('step', n, 'blocks', {cell(1, numel(names))}, 'wires', {[w(:, 1); w(:, 2)]});
for k = 1:numel(names)
    b = names{k};
    lib = get_param(b, 'ReferenceBlock');
    if isempty(lib), lib = get_param(b, 'AncestorBlock'); end
    type = get_param(b, 'BlockType');
    if isempty(lib), lib = ['built-in/' type]; end
    dp = get_param(b, 'DialogParameters');  f = {};
    if ~isempty(dp), f = fieldnames(dp); end
    keep = {};  prompts = {};  values = {};
    if ~startsWith(lib, 'built-in/'), load_system(strtok(lib, '/')); end
    for j = 1:numel(f)
        if endsWith(f{j}, {'_unit', '_conf'}), continue, end
        try
            v = get_param(b, f{j});  v0 = get_param(lib, f{j});
        catch
            continue
        end
        if ischar(v) && ~strcmp(v, v0)
            keep{end+1} = f{j};  prompts{end+1} = dp.(f{j}).Prompt;  values{end+1} = v; %#ok<AGROW>
        end
    end
    if strcmp(type, 'ToWorkspace'), lib = 'built-in/ToWorkspace'; end
    s.blocks{k} = struct('name', strrep(get_param(b, 'Name'), newline, ' '), 'lib', strrep(lib, newline, ' '), 'type', type, ...
        'pos', get_param(b, 'Position'), 'orient', get_param(b, 'Orientation'), 'set', {[keep prompts values]});
end
end
