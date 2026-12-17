function [t, v] = sx_get(node, var)
%SX_GET Time and values of a logged Simscape variable, e.g. sx_get(log.R1, 'v').
s = node.(var).series;
t = s.time;
v = s.values;
end
