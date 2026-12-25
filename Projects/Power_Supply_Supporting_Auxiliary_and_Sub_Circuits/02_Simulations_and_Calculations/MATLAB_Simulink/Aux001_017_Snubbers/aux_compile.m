function net = aux_compile(c)
%AUX_COMPILE Turn a circuit description into the structure used by AUX_NET.
net.esr = 1e-3;                      % series resistance of every capacitor [Ohm]
names = {};
for k = 1:size(c.els,1), names = [names c.els(k,3:4)]; end %#ok<AGROW>
names = setdiff(unique(names), {'0'});
net.nodes = names;  net.nn = numel(names);
id = @(s) find([strcmp(names, s) false], 1) .* any(strcmp(names, s));
nb = 0;  ns = 0;  x0 = [];  els = struct([]);  dio = [];
for k = 1:size(c.els,1)
    [type, name, a, b, val, ic] = c.els{k,:};
    q = struct('type',type, 'name',name, 'n1',nodeid(names,a), 'n2',nodeid(names,b), ...
               'a',a, 'b',b, 'val',val, 'ic',ic, 'branch',0, 'state',0);
    if any(type == 'VC'), nb = nb+1; q.branch = nb; end
    if any(type == 'CL'), ns = ns+1; q.state = ns; x0(ns,1) = ic; end %#ok<AGROW>
    if type == 'D', dio(end+1) = k; end %#ok<AGROW>
    if isempty(els), els = q; else, els(k) = q; end
end
net.els = els;  net.nb = nb;  net.x0 = x0;  net.diodes = dio;
net.pr = zeros(size(c.probes,1), 2);
for k = 1:size(c.probes,1)
    net.pr(k,:) = [nodeid(names, c.probes{k,2}), nodeid(names, c.probes{k,3})];
end
end

function i = nodeid(names, s)
if strcmp(s,'0'), i = 0; return, end
i = find(strcmp(names, s), 1);
assert(~isempty(i), 'Unknown node "%s"', s);
end
