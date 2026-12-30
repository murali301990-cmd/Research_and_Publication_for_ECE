%% setup_claude_ps_project.m
% Creates a modular power supply MATLAB project structured for Claude.
% Run it in the parent folder. Files that already exist are never changed, so it is safe to run it again.

projName = 'PowerSupply_Claude_Project';
rootDir  = fullfile(pwd, projName);
if ~isfolder(rootDir), mkdir(rootDir); end

folders = {'.claude/commands'; 'docs'; '01_Specs_and_Calcs'; '02_Models/Subsystems'; '03_Build_Scripts'; '04_Verification'; '05_Results_and_Reports/sim_logs'};
for i = 1:numel(folders)
    if ~isfolder(fullfile(rootDir, folders{i})), mkdir(fullfile(rootDir, folders{i})); end
end

files = {'CLAUDE.md'; '.claude/commands/calc-stage.md'; '.claude/commands/build-slx.md'; '.claude/commands/verify-sim.md'; ...
         'docs/00_System_Specs.md'; 'docs/01_Topology_Architecture.md'; 'docs/02_Simscape_Block_Map.md'; ...
         '01_Specs_and_Calcs/startup_init.m'; '01_Specs_and_Calcs/design_calculations.m'; ...
         '03_Build_Scripts/extract_ee_lib_paths.m'; '04_Verification/export_metrics_json.m'};
for i = 1:numel(files)
    if ~isfile(fullfile(rootDir, files{i})), fclose(fopen(fullfile(rootDir, files{i}), 'w')); end
end

% MATLAB project. A second run opens the project that is already there.
if ~isempty(dir(fullfile(rootDir, '*.prj')))
    proj = openProject(rootDir);
    fprintf('The project was already there and is open now:\n   %s\n', rootDir);
else
    try
        proj = matlab.project.createProject('Folder', rootDir, 'Name', projName);
        for i = 1:numel(folders)
            if ~startsWith(folders{i}, '.'), addFolderIncludingChildFiles(proj, fullfile(rootDir, folders{i})); end
        end
        for f = {'01_Specs_and_Calcs', '02_Models', '03_Build_Scripts', '04_Verification'}, addPath(proj, fullfile(rootDir, f{1})); end
        addStartupFile(proj, fullfile(rootDir, '01_Specs_and_Calcs', 'startup_init.m'));   % loads Specs, Boost, ... when the project opens
        fprintf('MATLAB project "%s" created at:\n   %s\n', projName, rootDir);
    catch ME
        fprintf('The folders are ready, but the MATLAB project was not created: %s\n   %s\n', ME.message, rootDir);
    end
end
