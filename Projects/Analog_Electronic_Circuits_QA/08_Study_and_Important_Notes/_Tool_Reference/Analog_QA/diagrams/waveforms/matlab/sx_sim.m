function out = sx_sim(m, stopTime, maxStep)
%SX_SIM Simulate a waveform model with full Simscape logging.
set_param(m, 'StopTime', num2str(stopTime), 'MaxStep', num2str(maxStep));
try, set_param(m, 'SimscapeLogLimitData', 'off'); catch, end
out = sim(m);
end
