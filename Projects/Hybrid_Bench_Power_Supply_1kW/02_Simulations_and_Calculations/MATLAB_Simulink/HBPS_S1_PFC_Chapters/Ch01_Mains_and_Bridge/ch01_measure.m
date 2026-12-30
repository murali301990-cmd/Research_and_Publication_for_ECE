function m = ch01_measure(o, name, file)
%CH01_MEASURE  Numbers of the last mains cycle (20 to 40 ms), the same ones the Scope shows under Signal Statistics.
g = @(n) o.logsout.getElement(n).Values;   has = o.logsout.getElementNames;   m = struct();
fprintf('%s\n', name);
for n = {'v_ac', 'i_ac', 'v_rect', 'v_D1'}
    if ~ismember(n{1}, has), continue, end
    q = g(n{1});   t = linspace(0.02, 0.04, 20001)';   x = interp1(q.Time, double(q.Data(:)), t);   m.(n{1}) = [t x];
    fprintf('  %-7s max %8.2f   min %8.2f   mean %8.2f   RMS %8.2f\n', n{1}, max(x), min(x), trapz(t, x)/0.02, sqrt(trapz(t, x.^2)/0.02));
end
a = m.v_ac(:,2).*m.i_ac(:,2);   if nargin > 2
    d = fullfile(fileparts(mfilename('fullpath')), 'waves');   if ~isfolder(d), mkdir(d); end
    c = struct2cell(structfun(@(x) round(x(1:40:end,2), 4), m, 'UniformOutput', false));   T = array2table([round(1e3*m.v_ac(1:40:end,1) - 20, 4), c{:}], 'VariableNames', [{'t_ms'}; fieldnames(m)]);
    writetable(T, fullfile(d, [file '.csv']));                                  % for the pictures of the guide
end
fprintf('  power from the mains %.1f W\n', trapz(m.v_ac(:,1), a)/0.02);
end
