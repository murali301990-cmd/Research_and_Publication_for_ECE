function T = run_snubbers(ids)
%RUN_SNUBBERS Build, simulate and check the Simscape and Simulink models of 001-017.
%  run_snubbers            all circuits (also rewrites results.md)
%  run_snubbers({'003'})   selected circuits
all_ids = arrayfun(@(k) sprintf('%03d',k), 1:17, 'UniformOutput', false);
if nargin < 1, ids = all_ids; end
here = fileparts(mfilename('fullpath'));  addpath(here);
for f = {'models','plots'}, if ~isfolder(fullfile(here,f{1})), mkdir(fullfile(here,f{1})); end, end
addpath(fullfile(here,'models'));
T = {};  bad = {};
for n = 1:numel(ids)
    c = aux_circuits(ids{n});
    names = {['Aux' c.id '_Simscape'], ['Aux' c.id '_Simulink']};
    try
        aux_build_simscape(c, names{1}, fullfile(here,'models'));
        aux_build_simulink(c, names{2}, fullfile(here,'models'));
        g = linspace(0, c.tstop, 4001).';  Y = cell(1,2);  R = cell(1,2);
        for m = 1:2
            out = sim(names{m});
            t = out.probes.Time;  d = squeeze(out.probes.Data);
            if size(d,1) ~= numel(t), d = d.'; end
            [t, k] = unique(t, 'last');  d = d(k,:);
            R{m} = {t, d};  Y{m} = interp1(t, d, g);
            close_system(names{m}, 0);
        end
        span = max(Y{1}) - min(Y{1});  span(span == 0) = 1;
        rmsd = max(sqrt(mean((Y{1}-Y{2}).^2)) ./ span);
        agree = rmsd < 0.03;
        if ~agree, bad{end+1} = [c.id ' models differ']; end %#ok<AGROW>
        fprintf('\n%s %s : model difference %.2f%% rms %s\n', c.id, c.title, 100*rmsd, tern(agree,'OK','FAIL'));
        for k = 1:size(c.checks,1)
            [lab, kind, ex, fun, unit] = c.checks{k,:};
            v1 = fun(R{1}{:});  v2 = fun(R{2}{:});
            if strcmp(kind,'max'), ok = v1 <= ex && v2 <= ex; verdict = tern(ok,'within limit','OVER LIMIT');
            else, dev = 100*(v1-ex)/ex; ok = abs(dev) <= 10; verdict = sprintf('%+.0f%%%s', dev, tern(ok,'',' differs')); end
            fprintf('   %-52s expected %10.4g  Simscape %10.4g  Simulink %10.4g %-5s %s\n', lab, ex, v1, v2, unit, verdict);
            T(end+1,:) = {c.id, c.title, lab, ex, v1, v2, unit, verdict, 100*rmsd}; %#ok<AGROW>
        end
        fig = figure('Visible','off','Position',[0 0 900 260*size(c.probes,1)]);
        for p = 1:size(c.probes,1)
            subplot(size(c.probes,1),1,p); plot(g*1e6, Y{1}(:,p), g*1e6, Y{2}(:,p), '--'); grid on
            ylabel(c.probes{p,1}, 'Interpreter','none')
            if p == 1, title([c.id ' ' c.title]); legend('Simscape','Simulink'); end
        end
        xlabel('Time [us]   (traces ending in _mV are currents: 1 mV = 1 A)', 'Interpreter','none')
        exportgraphics(fig, fullfile(here,'plots',['Aux' c.id '.png']), 'Resolution', 100);  close(fig)
    catch err
        msg = err.message;  for q = 1:numel(err.cause), msg = [msg ' | ' err.cause{q}.message]; end %#ok<AGROW>
        fprintf('\n%s %s : ERROR %s\n', c.id, c.title, msg);
        bad{end+1} = [c.id ' error']; %#ok<AGROW>
        for m = 1:2, if bdIsLoaded(names{m}), close_system(names{m},0); end, end
    end
end
if nargin < 1
    fid = fopen(fullfile(here,'results.md'), 'w');
    fprintf(fid, '# Circuits 001-017: model results\n\n| No. | Circuit | Check | Expected | Simscape | Simulink | Unit | Verdict |\n|---|---|---|---|---|---|---|---|\n');
    for k = 1:size(T,1), fprintf(fid, '| %s | %s | %s | %.4g | %.4g | %.4g | %s | %s |\n', T{k,1:8}); end
    fclose(fid);
end
fprintf('\nProblems: %s\n', tern(isempty(bad), 'none', strjoin(bad, '; ')));
end

function s = tern(c, a, b), if c, s = a; else, s = b; end, end
