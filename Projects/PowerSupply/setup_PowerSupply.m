%% setup_PowerSupply.m
% Opens the one master project, or creates it if it does not exist yet. It never makes a project inside a project.
%   1. The script lies in the master project folder: that project is opened, wherever you start the script.
%   2. You are somewhere inside the master project: that project is opened.
%      If its .prj file is missing in case 1 or 2, it is made again in the same folder.
%   3. You are inside another MATLAB project: the script stops.
%   4. Otherwise the master project is created in the current folder.
% Files that already exist are never changed.

projName = 'PowerSupply';
isMaster = @(d) isfile(fullfile(d, [projName '.prj'])) || endsWith(d, [filesep projName]);   % has the project file, or the project name
rootDir  = fileparts(mfilename('fullpath'));
if ~isMaster(rootDir)
    rootDir = fullfile(pwd, projName);
    up = pwd;
    while true                                              % look in this folder and in every folder above it
        if isMaster(up), rootDir = up; break, end
        if ~isempty(dir(fullfile(up, '*.prj')))
            error('This folder belongs to another MATLAB project:\n   %s\nGo to a folder outside it and start the script again.', up);
        end
        if strcmp(fileparts(up), up), break, end
        up = fileparts(up);
    end
end
if ~isfolder(rootDir), mkdir(rootDir); end

folders = {'.claude/commands'; 'docs'; '02_Simulations_and_Calculations/Specs_and_Calcs'; '02_Simulations_and_Calculations/Models/Subsystems'; '02_Simulations_and_Calculations/Build_Scripts'; '02_Simulations_and_Calculations/Verification'; '02_Simulations_and_Calculations/Results_and_Reports/sim_logs'; ...
           '01_Datasheets_and_References'; '03_Hardware_Design_ECAD'; ...
           '04_Digital_Oscilloscope_CRO'; '05_Study_and_Important_Notes'; '06_Interactive_Sandboxes'; '99_Archive'};
for i = 1:numel(folders)
    if ~isfolder(fullfile(rootDir, folders{i})), mkdir(fullfile(rootDir, folders{i})); end
end

files = {'CLAUDE.md'; '.claude/commands/calc-stage.md'; '.claude/commands/build-slx.md'; '.claude/commands/verify-sim.md'; ...
         'docs/00_System_Specs.md'; 'docs/01_Topology_Architecture.md'; 'docs/02_Simscape_Block_Map.md'; ...
         '02_Simulations_and_Calculations/Specs_and_Calcs/startup_init.m'; '02_Simulations_and_Calculations/Specs_and_Calcs/design_calculations.m'; ...
         '02_Simulations_and_Calculations/Build_Scripts/extract_ee_lib_paths.m'; '02_Simulations_and_Calculations/Verification/export_metrics_json.m'};
for i = 1:numel(files)
    if ~isfile(fullfile(rootDir, files{i})), fclose(fopen(fullfile(rootDir, files{i}), 'w')); end
end

% MATLAB project. A second run opens the project that is already there.
if ~isempty(dir(fullfile(rootDir, '*.prj')))
    proj = openProject(rootDir);
    for i = 1:numel(folders)                                            % folders that were added to the list later
        if ~startsWith(folders{i}, '.') && isempty(findFile(proj, fullfile(rootDir, folders{i}))), addFolderIncludingChildFiles(proj, fullfile(rootDir, folders{i})); end
    end
    fprintf('The project was already there and is open now:\n   %s\n', rootDir);
else
    try
        proj = matlab.project.createProject('Folder', rootDir, 'Name', projName);
        for i = 1:numel(folders)
            if ~startsWith(folders{i}, '.'), addFolderIncludingChildFiles(proj, fullfile(rootDir, folders{i})); end
        end
        for f = {'02_Simulations_and_Calculations/Specs_and_Calcs', '02_Simulations_and_Calculations/Models', '02_Simulations_and_Calculations/Build_Scripts', '02_Simulations_and_Calculations/Verification'}, addPath(proj, fullfile(rootDir, f{1})); end
        addStartupFile(proj, fullfile(rootDir, '02_Simulations_and_Calculations/Specs_and_Calcs', 'startup_init.m'));   % loads Specs, Boost, ... when the project opens
        fprintf('MATLAB project "%s" created at:\n   %s\n', projName, rootDir);
    catch ME
        fprintf('The folders are ready, but the MATLAB project was not created: %s\n   %s\n', ME.message, rootDir);
    end
end
