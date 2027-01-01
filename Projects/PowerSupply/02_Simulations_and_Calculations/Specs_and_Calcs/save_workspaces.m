function save_workspaces(topics)
%SAVE_WORKSPACES  Writes one workspace file per topic, with every struct that the model of this topic needs.
%   save_workspaces        all topics that have a script
%   save_workspaces(1)     only topic 1
%   The scripts init_<topic>.m stay the master. Run this again after you change one of them.
%   To load a file, double-click it in the Current Folder panel.
T = {'AC_Mains_Input', 'AC_DC_Front_End', 'PFC_Stage', 'High_Voltage_Bus', 'Isolated_SMPS', 'DC_DC_Conversion'};
here = fileparts(mfilename('fullpath'));  if nargin < 1, topics = 1:numel(T); end
for k = topics
    if ~isfile(fullfile(here, ['init_' T{k} '.m'])), continue, end
    s = one_(['init_' T{k}]);  f = fullfile(here, [T{k} '_workspace.mat']);  save(f, '-struct', 's');
    fprintf('%s_workspace.mat: %s\n', T{k}, strjoin(fieldnames(s), ', '));
end
end

function s_ = one_(script_)
% The script runs in the workspace of this function, so nothing in your own workspace changes.
eval(script_);  s_ = struct();  v_ = whos;
for k_ = 1:numel(v_)
    if strcmp(v_(k_).class, 'struct') && ~strcmp(v_(k_).name, 's_'), s_.(v_(k_).name) = eval(v_(k_).name); end
end
end
