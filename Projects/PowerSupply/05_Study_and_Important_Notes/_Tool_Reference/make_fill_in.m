function make_fill_in(topics)
%MAKE_FILL_IN  Writes <Topic>_fill_in.mat: the workspace of a topic with every value of this topic empty (NaN), to be filled by mouse in the Variables editor.
%   Workspace/<topic>_fill.json tells the guide what to type. Tables with more than eight numbers stay filled. The typed values are put into the empty file and compared.
here = fileparts(mfilename('fullpath'));  calc = fullfile(fileparts(fileparts(here)), '02_Simulations_and_Calculations', 'Specs_and_Calcs');
file = ["AC_Mains_Input" "AC_DC_Front_End" "PFC_Stage" "High_Voltage_Bus" "Isolated_SMPS" "DC_DC_Conversion"];  if nargin < 1, topics = 1:numel(file); end
for t = topics
    W = load(fullfile(calc, file(t) + "_workspace.mat"));  E = W;  B = struct();  out = {};
    if t > 1, B = load(fullfile(calc, file(t-1) + "_workspace.mat")); end
    need = "";  own = ["" "" "" "" "Iso" "Dc"];  fun = ["" "" "" "" "iso_steps" "dc_steps"];  let = ["" "" "" "" "I" "D"];      % struct of the topic, its function for the solver steps, the letter of the struct there
                                                     % from topic 5 on only the values that a mask or the function for the solver steps reads are empty; the results of that function stay filled
    if t > 4, m = jsondecode(fileread(fullfile(here, sprintf('T%02d', t), 'model_masks.json')));  need = setdiff([string(regexp(strjoin({m.value}), '\w+\.\w+', 'match')) own(t) + "." + string(regexp(fileread(fullfile(calc, fun(t) + ".m")), "(?<=\<" + let(t) + "\.)\w+", 'match'))], ["SimCtrl.Ts_sim" "Iso.Ts" "Iso.Ts_log" "Iso.n_dead" "Iso.n_iso" "Iso.n_trip" "Iso.n_trip_t" "Iso.n_son" "Iso.n_smin" "Iso.n_cyc" "Iso.a_o" "Iso.a_opt" "Dc." + ["Ts" "Ts_log" "n_dead" "n_trip" "t_tr" "a_o" "th_0" "S_ref" "b_d" "a_d"]]); end
    for s = string(fieldnames(W))'
        for f = string(fieldnames(W.(s)))'
            v = W.(s).(f);  old = isfield(B, s) && isfield(B.(s), f) && isequaln(B.(s).(f), v);
            if old, continue, end
            r = struct('struct', s, 'field', f, 'size', sprintf('%dx%d', size(v)), 'type', {{}}, 'full', numel(v) > 8 || t > 4 && ~any(need == s + "." + f));
            if ~r.full, r.type = arrayfun(@(x) short(x, startsWith(f, "Ts_")), v(:)', 'UniformOutput', false);  E.(s).(f) = nan(size(v)); end
            out{end+1} = r; %#ok<AGROW>
        end
    end
    save(fullfile(calc, file(t) + "_fill_in.mat"), '-struct', 'E');
    T = load(fullfile(calc, file(t) + "_fill_in.mat"));  worst = 0;  n = 0;                    % type every value into the empty file and compare
    for k = 1:numel(out)
        r = out{k};  if r.full, continue, end
        T.(r.struct).(r.field)(:) = str2double(r.type);  v = W.(r.struct).(r.field);  n = n + 1;
        worst = max([worst, abs(T.(r.struct).(r.field)(:)' - v(:)')./max(abs(v(:)'), realmin)]);
    end
    for s = string(fieldnames(W))', for f = string(fieldnames(W.(s)))', assert(~any(isnan(T.(s).(f)(:))), s + "." + f), end, end
    fprintf('T%02d: %d values to type, %d large tables stay filled, largest deviation %.1e\n', t, n, numel(out) - n, worst);  assert(worst < 1e-6)
    save(fullfile(tempdir, sprintf('typed_T%02d.mat', t)), '-struct', 'T');
    h = fopen(fullfile(here, 'Workspace', sprintf('T%02d_fill.json', t)), 'w');  fwrite(h, unicode2native(jsonencode(out), 'UTF-8'));  fclose(h);
end
end

function c = short(x, exact)                                        % the shortest text that is still exact enough
tol = 5e-7;  if exact, tol = 1e-15; end
for d = 1:17
    c = regexprep(sprintf('%.*g', d, x), 'e([+-])0+(\d)', 'e$1$2');
    if abs(str2double(c) - x) <= tol*abs(x), break, end
end
end
