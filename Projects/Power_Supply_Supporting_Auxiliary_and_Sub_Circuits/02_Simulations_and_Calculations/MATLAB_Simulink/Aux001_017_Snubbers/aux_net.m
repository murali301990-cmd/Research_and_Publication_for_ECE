function y = aux_net(u, net)
%AUX_NET State derivatives and probe voltages of a switched R-L-C-diode netlist.
%  u = [t; x]   x = capacitor voltages and inductor currents (net.states order)
%  y = [dx/dt; probe voltages]
t = u(1);  x = u(2:end);
e = net.els;  nn = net.nn;  nb = net.nb;
A0 = zeros(nn+nb);  z0 = zeros(nn+nb, 1);
A0(1:nn,1:nn) = 1e-9*eye(nn);
dio = net.diodes;  nd = numel(dio);
for k = 1:numel(e)
    q = e(k);  i = q.n1;  j = q.n2;
    switch q.type
        case 'R', A0 = stampG(A0, i, j, 1/q.val, nn);
        case 'S'
            if pwl(q.val, t) > 0.5, g = 1/0.02; else, g = 1e-6; end
            A0 = stampG(A0, i, j, g, nn);
        case {'V','C'}
            b = nn + q.branch;                     % branch current flows n1 -> n2
            if i, A0(i,b) = A0(i,b) + 1; A0(b,i) = A0(b,i) + 1; end
            if j, A0(j,b) = A0(j,b) - 1; A0(b,j) = A0(b,j) - 1; end
            if q.type == 'C', A0(b,b) = -net.esr; z0(b) = x(q.state); else, z0(b) = pwl(q.val, t); end
        case 'I', z0 = stampI(z0, i, j, pwl(q.val, t));
        case 'L', z0 = stampI(z0, i, j, x(q.state));
    end
end
% piecewise-linear diodes: flip the most inconsistent one until all agree
on = false(nd,1);
for it = 1:(6*nd+10)
    A = A0;  z = z0;
    for m = 1:nd
        q = e(dio(m));  Vf = q.val(1);  Ron = q.val(2);  Goff = 1e-7;
        if on(m)
            A = stampG(A, q.n1, q.n2, 1/Ron, nn);
            z = stampI(z, q.n1, q.n2, Vf*(Goff - 1/Ron));
        else
            A = stampG(A, q.n1, q.n2, Goff, nn);
        end
    end
    s = A \ z;
    worst = 0;  err = 1e-9;
    for m = 1:nd
        q = e(dio(m));  dv = node(s,q.n1) - node(s,q.n2) - q.val(1);
        if (on(m) && -dv > err) || (~on(m) && dv > err), err = abs(dv); worst = m; end
    end
    if worst == 0, break, end
    on(worst) = ~on(worst);
end
dx = zeros(numel(x),1);
for k = 1:numel(e)
    q = e(k);
    if q.type == 'C', dx(q.state) = s(nn+q.branch)/q.val; end
    if q.type == 'L', dx(q.state) = (node(s,q.n1) - node(s,q.n2))/q.val; end
end
p = zeros(size(net.pr,1),1);
for k = 1:numel(p), p(k) = node(s,net.pr(k,1)) - node(s,net.pr(k,2)); end
y = [dx; p];
end

function v = node(s, i), if i, v = s(i); else, v = 0; end, end

function A = stampG(A, i, j, g, ~)
if i, A(i,i) = A(i,i) + g; end
if j, A(j,j) = A(j,j) + g; end
if i && j, A(i,j) = A(i,j) - g; A(j,i) = A(j,i) - g; end
end

function z = stampI(z, i, j, I)   % current I from node i to node j through the element
if i, z(i) = z(i) - I; end
if j, z(j) = z(j) + I; end
end

function v = pwl(tab, t)
if isscalar(tab), v = tab; return, end
n = size(tab,1);
if t <= tab(1,1), v = tab(1,2); return, end
if t >= tab(n,1), v = tab(n,2); return, end
k = find(tab(:,1) <= t, 1, 'last');
v = tab(k,2) + (tab(k+1,2)-tab(k,2))*(t-tab(k,1))/(tab(k+1,1)-tab(k,1));
end
