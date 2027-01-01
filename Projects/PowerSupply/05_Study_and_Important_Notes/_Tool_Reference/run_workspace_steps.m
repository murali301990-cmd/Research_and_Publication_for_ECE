%RUN_WORKSPACE_STEPS  Executes the hands-on steps of the workspace guides line by line and stores what the workspace shows after each line.
%   First:  python -X utf8 workspace_steps.py steps.json     then in MATLAB:  steps_ = 'steps.json';  run_workspace_steps
%   The result of all steps must be equal to the init scripts, also when all lines are pasted as one single line.
here_ = fileparts(mfilename('fullpath'));  calc_ = fullfile(fileparts(fileparts(here_)), '02_Simulations_and_Calculations', 'Specs_and_Calcs');  addpath(calc_);
all_ = jsondecode(fileread(steps_));  save_workspaces(cellfun(@(t) str2double(t(2:3)), fieldnames(all_)'));
file_ = struct('T01', 'AC_Mains_Input', 'T02', 'AC_DC_Front_End', 'T03', 'PFC_Stage', 'T04', 'High_Voltage_Bus', 'T05', 'Isolated_SMPS', 'T06', 'DC_DC_Conversion');  before_ = struct('T01', '', 'T02', 'AC_Mains_Input', 'T03', 'AC_DC_Front_End', 'T04', 'PFC_Stage', 'T05', 'High_Voltage_Bus', 'T06', 'Isolated_SMPS');
S_ = 'Specs|SimCtrl|Boost|DCDC|Ctrl|Grid|AcIn|Down|Fe|Pfc|Bus|Iso|Up|Dc';  N_ = strsplit(S_, '|');
for t_ = fieldnames(all_)'
    clear(N_{:});  if ~isempty(before_.(t_{1})), load(fullfile(calc_, [before_.(t_{1}) '_workspace.mat'])); end
    H_ = '';  if strcmp(t_{1}, 'T04'), H_ = '|(?:P|Vo|w1)\>'; elseif strcmp(t_{1}, 'T05'), H_ = '(?:\(\d\))?|(?:Vb|Vlo|Vhi)\>'; elseif strcmp(t_{1}, 'T06'), H_ = '(?:\(\d\))?|(?:mb_|I_|C_)\>'; end                                    % helpers that are shown as numbers too
    qr_ = all_.(t_{1});  if ~iscell(qr_), qr_ = num2cell(qr_); end
    out_ = {};  flat_ = '';
    for kr_ = 1:numel(qr_)
        l_ = qr_{kr_}.lines;  if ~iscell(l_), l_ = num2cell(l_); end
        for j_ = 1:numel(l_)
            old_ = struct();  for n_ = N_, if exist(n_{1}, 'var'), old_.(n_{1}) = eval(n_{1}); end, end
            st_ = l_{j_}.st;  sub_ = struct();  val_ = struct();  flat_ = [flat_ strjoin(st_, ';') ';']; %#ok<AGROW>
            for i_ = 1:numel(st_)
                a_ = regexp(st_{i_}, ['^((?:' S_ ')\.\w+)\s*=\s*(.*)$'], 'tokens', 'once');  x_ = '';
                if ~isempty(a_)
                    x_ = a_{2};  [r_, p_] = regexp(x_, ['(?<![\w.])(?:(?:' S_ ')\.\w+' H_ ')'], 'match', 'split');
                    for m_ = 1:numel(r_), try v_ = eval(r_{m_});  if isscalar(v_) && isnumeric(v_), r_{m_} = regexprep(sprintf('%.5g', v_), 'e([+-])0*(\d)', 'e$1$2'); end, catch, end, end
                    x_ = strjoin(p_, r_);
                    try y_ = eval(x_); catch, y_ = NaN; end
                end
                eval([st_{i_} ';']);
                if ~isempty(a_)
                    v_ = eval(a_{1});  if isa(v_, 'function_handle'), continue, end
                    if numel(y_) ~= numel(v_), y_ = NaN; end, e_ = max(abs(double(y_(:)) - double(v_(:))))/max([abs(double(v_(:))); 1e-300]);
                    sub_.(strrep(a_{1}, '.', '__')) = struct('text', x_, 'err', e_);  val_.(strrep(a_{1}, '.', '__')) = v_;
                end
            end
            ch_ = {};
            for n_ = N_
                if ~exist(n_{1}, 'var'), continue, end
                new_ = eval(n_{1});
                for f_ = fieldnames(new_)'
                    id_ = [n_{1} '__' f_{1}];  if isa(new_.(f_{1}), 'function_handle'), continue, end      % a formula, deleted again at the end
                    if isfield(val_, id_) && ~isequaln(val_.(id_), new_.(f_{1})), sub_.(id_).err = NaN; end           % changed again in the same line
                    if isfield(sub_, id_) || ~isfield(old_, n_{1}) || ~isfield(old_.(n_{1}), f_{1}) || ~isequaln(old_.(n_{1}).(f_{1}), new_.(f_{1}))
                        v_ = new_.(f_{1});  s_ = size(v_);
                        if isscalar(v_), d_ = strtrim(evalc('disp(v_)')); elseif numel(v_) <= 6, d_ = mat2str(v_, 4); else, d_ = sprintf('%dx%d double', s_); end
                        w_ = struct('name', [n_{1} '.' f_{1}], 'show', d_, 'min', min(v_(:)), 'max', max(v_(:)), 'sub', '', 'err', 0);
                        if isfield(sub_, id_), w_.sub = sub_.(id_).text;  w_.err = sub_.(id_).err; end
                        ch_{end+1} = w_; %#ok<SAGROW>
                    end
                end
            end
            out_{end+1} = struct('no', l_{j_}.no, 'file', qr_{kr_}.file, 'changed', {ch_}); %#ok<SAGROW>
        end
    end
    ref_ = load(fullfile(calc_, [file_.(t_{1}) '_workspace.mat']));  ok_ = true;
    for n_ = fieldnames(ref_)', ok_ = ok_ && isequaln(ref_.(n_{1}), eval(n_{1})); end
    clear(N_{:});  if ~isempty(before_.(t_{1})), load(fullfile(calc_, [before_.(t_{1}) '_workspace.mat'])); end
    eval(flat_);  one_ = true;  for n_ = fieldnames(ref_)', one_ = one_ && isequaln(ref_.(n_{1}), eval(n_{1})); end
    fprintf('%s: %d lines, equal to the script %d, equal as one single line %d\n', t_{1}, numel(out_), ok_, one_);  assert(ok_ && one_)
    c_ = struct();  for n_ = fieldnames(ref_)', c_.(n_{1}) = numel(fieldnames(ref_.(n_{1}))); end
    f_ = fopen(fullfile(here_, 'Workspace', [t_{1} '.json']), 'w');  fwrite(f_, unicode2native(jsonencode(struct('lines', {out_}, 'structs', c_)), 'UTF-8'));  fclose(f_);
end
