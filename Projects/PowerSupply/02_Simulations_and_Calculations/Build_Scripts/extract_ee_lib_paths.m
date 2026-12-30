%% extract_ee_lib_paths.m
% Scans the installed Simscape libraries and writes the exact block paths to docs/02_Simscape_Block_Map.md.
% Library names may contain a line break. It is compared as a space, and written as \n in the table.

libs = {'ee_lib', 'fl_lib', 'nesl_utility', 'ee_sl_lib'};                % ee_sl_lib holds the PWM generators
targetBlocks = {'Solver Configuration', 'Electrical Reference', 'AC Voltage Source', 'DC Voltage Source', 'Controlled Voltage Source', ...
    'Controlled Current Source', 'Diode', 'N-Channel MOSFET', 'IGBT', 'Inductor', 'Capacitor', 'Resistor', 'Current Sensor', ...
    'Voltage Sensor', 'PS-Simulink Converter', 'Simulink-PS Converter', 'PWM Generator', 'Connection Label'};

allPaths = {};
for k = 1:numel(libs)
    load_system(libs{k});
    allPaths = [allPaths; find_system(libs{k}, 'MatchFilter', @Simulink.match.allVariants, 'LookUnderMasks', 'all', 'Type', 'block')]; %#ok<AGROW>
end
clean   = regexprep(allPaths, '\s+', ' ');
rows    = strings(0, 1);
missing = strings(0, 1);
for b = 1:numel(targetBlocks)
    hit = find(endsWith(clean, ['/' targetBlocks{b}]));
    if isempty(hit)
        near = unique(clean(contains(regexprep(clean, '^.*/', ''), targetBlocks{b}, 'IgnoreCase', true)));
        missing(end+1) = sprintf('- **%s:** no block with exactly this name. Similar: %s', targetBlocks{b}, strjoin("`" + string(near(1:min(end, 6))) + "`", ', ')); %#ok<SAGROW>
    end
    for m = hit'
        p = allPaths{m};
        if contains(p, newline), use = sprintf('sprintf(''%s'')', strrep(p, newline, '\n')); else, use = ['''' p '''']; end
        rows(end+1) = sprintf('| %s | `%s` | `%s` |', targetBlocks{b}, clean{m}, use); %#ok<SAGROW>
    end
end

outFile = fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'docs', '02_Simscape_Block_Map.md');
fid = fopen(outFile, 'w', 'n', 'UTF-8');
fprintf(fid, '# Verified Simscape paths (MATLAB R%s)\n\nWritten by `02_Simulations_and_Calculations/Build_Scripts/extract_ee_lib_paths.m`. Copy the last column into `add_block`.\n\n', version('-release'));
fprintf(fid, '| Component | Path to read | Use in add_block |\n| :--- | :--- | :--- |\n');
fprintf(fid, '%s\n', rows);
if ~isempty(missing), fprintf(fid, '\n## Not in these libraries\n\n');  fprintf(fid, '%s\n', missing); end
fclose(fid);
fprintf('%d paths written to %s, %d names not found\n', numel(rows), outFile, numel(missing));
