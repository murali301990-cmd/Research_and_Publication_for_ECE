function join_parts(outdir)
%JOIN_PARTS  Join the part_N.mat files of export_steps(..., full) into run_output.txt and draw the figures of all steps.
p = dir(fullfile(outdir, 'part_*.mat'));  T = {};  s = struct();
for k = 1:numel(p)
    q = load(fullfile(outdir, p(k).name));  heads = q.heads;
    for i = 1:numel(heads)
        n = sscanf(heads{i}, '%%%% Step %d');
        if ismember(n, q.full), T{i} = q.texts{i}; end %#ok<AGROW>
    end
    G = fieldnames(q.s_);  G = G{1};  own = fieldnames(q.s_.(G));
    for i = 1:numel(own)
        if q.s_.(G).(own{i}).step_ok, s.(G).(own{i}) = q.s_.(G).(own{i}).d; end
    end
end
assert(numel(T) == numel(heads) && ~any(cellfun(@isnumeric, T)), 'A step is missing: every step needs one part.');
f = fopen(fullfile(outdir, 'run_output.txt'), 'w', 'n', 'UTF-8');
for i = 1:numel(T), fwrite(f, unicode2native(sprintf('######## %s\n%s\n', heads{i}, T{i}), 'UTF-8')); end
fclose(f);
for i = 1:numel(T), step_figure(sscanf(heads{i}, '%%%% Step %d'), s, outdir); end
end
