function summary = export_metrics_json(out, Specs)
%EXPORT_METRICS_JSON  Steady-state results of a power supply simulation, written to metrics_summary.json for Claude.
%   out = sim('model');  export_metrics_json(out, Specs)
%   The model needs Simscape logging named "simlog" and four sensors at the top level:
%   Vin_Sensor, Iin_Sensor, Vout_Sensor, Iout_Sensor. Run out.simlog.print to see all names.

if nargin < 2 || ~any(strcmp(out.who, 'simlog'))
    error('Call it as export_metrics_json(out, Specs), where out is the simulation output that holds "simlog".');
end
need = {'Vin_Sensor', 'V', 'V'; 'Iin_Sensor', 'I', 'A'; 'Vout_Sensor', 'V', 'V'; 'Iout_Sensor', 'I', 'A'};
for k = 1:4
    if ~hasChild(out.simlog, need{k,1}), error('There is no sensor "%s" at the top level of the model.', need{k,1}); end
end

% The last two mains cycles, on an even grid with a whole number of cycles
f_line = 50;
if isfield(Specs, 'f_line'), f_line = Specs.f_line; end
Fs = 200e3;   N = round(2*Fs/f_line);
t_all = out.simlog.Vout_Sensor.V.series.time;
if t_all(end) < 2/f_line, error('The simulation must cover at least two mains cycles (%.0f ms).', 2e3/f_line); end
t = t_all(end) - (N:-1:1)'/Fs;
x = zeros(N, 4);
for k = 1:4
    s = out.simlog.(need{k,1}).(need{k,2}).series;   [ts, i] = unique(s.time, 'last');   v = s.values(need{k,3});
    x(:,k) = interp1(ts, v(i), t, 'linear');
end
vin = x(:,1);   iin = x(:,2);   vout = x(:,3);   iout = x(:,4);

Pin = mean(vin.*iin);   Pout = mean(vout.*iout);
I1  = @(h) 2*abs(mean(iin.*exp(-2j*pi*h*f_line*t)));                 % peak value of harmonic h
Ih  = arrayfun(I1, 1:40);

summary.Timestamp       = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
summary.Target_Vout_V   = Specs.Vout_bus;
summary.Measured_Vout_V = round(mean(vout), 2);
summary.Vout_Ripple_Vpp = round(max(vout) - min(vout), 2);
summary.Vout_Ripple_Pct = round(100*(max(vout) - min(vout))/mean(vout), 2);
summary.Pin_W           = round(Pin, 2);
summary.Pout_W          = round(Pout, 2);
summary.Efficiency_Pct  = round(100*Pout/Pin, 2);
summary.Power_Factor    = round(Pin/(rms(vin)*rms(iin)), 4);
summary.Input_THD_Pct   = round(100*norm(Ih(2:end))/Ih(1), 2);        % harmonics 2 to 40, without switching ripple

outPath = fullfile(fileparts(mfilename('fullpath')), 'metrics_summary.json');
fid = fopen(outPath, 'w');   fprintf(fid, '%s', jsonencode(summary, 'PrettyPrint', true));   fclose(fid);
fprintf('Metrics written to %s\n', outPath);
if ~nargout, disp(summary), clear summary, end
end
