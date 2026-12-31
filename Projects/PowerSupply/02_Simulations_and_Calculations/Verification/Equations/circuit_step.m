function N = circuit_step(N, eport, c)
%CIRCUIT_STEP  One time step: the current law at every inner node, solved together with the equations of all parts.
%   eport  potentials of the ports, V.   c  command of every part (0 where a part has none).
%   Result: N.e potentials of all nodes, N.v and N.i voltage and current of every part (from node + to node -), N.x states, N.on switched on.
%   Every part is a straight line i = G*v + J in the present step. A diode, thyristor, varistor or fuse may change its line, so the step is repeated until no part changes.
E = N.E;  n = numel(E);  h = N.h;  on = N.on;
for k = 1:n, if E(k).kind == 'S', on(k) = c(k) > E(k).q(3); elseif E(k).kind == 'Q', on(k) = 2*(c(k) > E(k).q(3)) + mod(on(k), 2); end, end
for pass = 1:30
    J = zeros(1, n);  J2 = J;
    for k = 1:n                                                         % the part that remembers the step before
        q = E(k).q;  x = N.x(k, 1);
        switch E(k).kind
            case 'L', if N.first, J(k) = x; else, J(k) = q(1)/h*x/(q(2) + q(1)/h); end
            case 'K', if N.first, J(k) = x; else, [~, i0, f0, m0] = k_line(q, on(k));  J(k) = i0 + (x - f0)/m0; end
            case 'C', if N.first, J(k) = -x/q(2); else, J(k) = -x/(q(2) + h/q(1)); end
            case 'D', J(k) = -on(k)*q(1)*(1 - q(2)*q(3))/q(2);
            case 'T', J(k) = -on(k)*q(1)*(1 - q(2)*q(3))/q(2);
            case 'Q', J(k) = mod(on(k), 2)*q(4)*(1 - q(5)*q(6))/q(5);
            case 'Z', g = z_line(q, on(k), h, N.first);  J(k) = (-on(k)*(q(1)/q(2) - q(1)/q(3)) - (~N.first)*q(4)/h*x)/(1 + g*q(5));
            case 'I', J(k) = c(k);
            case 'V', J(k) = c(k);
            case 'M', if N.first, J(k) = x;  J2(k) = N.x(k, 2); else, m = q(3)*sqrt(q(1)*q(2));  w = ([q(4) 0; 0 q(5)] + [q(1) m; m q(2)]/h) \ ([q(1) m; m q(2)]/h*N.x(k, :)');  J(k) = w(1);  J2(k) = w(2); end
        end
    end
    key = char([N.first on + 1000]);
    if ~isKey(N.inv, key), N.inv(key) = matrix(N, on); end
    S = N.inv(key);  r = S.K*[eport(:); J(:); J2(:)];  e = [eport(:); r(1:numel(N.node) - N.np)];  j = r(numel(N.node) - N.np + 1:end);
    v = e(N.p(:,1)) - e(N.p(:,2));  i = S.G.*v + J(:);  i2 = zeros(n, 1);  v2 = i2;
    for k = find([E.kind] == 'U'), i(k) = 0; end
    for k = 1:n
        if S.row(k), i(k) = j(S.row(k)); end
        if any(E(k).kind == 'XM'), v2(k) = e(N.two(k,1)) - e(N.two(k,2)); end
        if E(k).kind == 'X', i2(k) = -E(k).q(1)*i(k); elseif E(k).kind == 'M', w = S.M{k}*[v(k); v2(k)] + [J(k); J2(k)];  i(k) = w(1);  i2(k) = w(2); end
    end
    new = on;
    for k = 1:n
        q = E(k).q;
        switch E(k).kind
            case 'K', if ~N.first, new(k) = k_part(q, N.x(k, 1) + h*v(k)/q(1)); end
            case 'D', new(k) = v(k) > q(1);
            case 'T', new(k) = v(k) > q(1) && (N.on(k) || c(k) > q(4));
            case 'Q', new(k) = 2*(on(k) >= 2) + (-v(k) > q(4));
            case 'Z', w = v(k) - q(5)*i(k);  new(k) = (w > q(1)) - (w < -q(1));
            case 'F', new(k) = on(k) || N.x(k, 1) + h*i(k)^2*(abs(i(k)) > q(4)) >= q(3);          % 1 = blown, stays blown
        end
    end
    if isequal(new, on), break, end
    on = new;
end
for k = 1:n                                                             % states for the next step
    q = E(k).q;
    switch E(k).kind
        case 'L', N.x(k, 1) = i(k) - q(3)*v(k);
        case 'K', if N.first, [~, i0, f0, m0] = k_line(q, k_part(q, 0));  N.x(k, 1) = f0 + (N.x(k, 1) - i0)*m0; else, N.x(k, 1) = N.x(k, 1) + h*v(k)/q(1); end
        case 'C', if ~N.first, N.x(k, 1) = v(k) - q(2)*i(k); end
        case 'Z', N.x(k, 1) = v(k) - q(5)*i(k);
        case 'M', if ~N.first, N.x(k, :) = [i(k) - q(6)*v(k), i2(k) - q(7)*v2(k)]; end
        case 'F', N.x(k, 1) = N.x(k, 1) + h*i(k)^2*(abs(i(k)) > q(4));
    end
end
N.on = on;  N.e = e';  N.v = v';  N.i = i';  N.v2 = v2';  N.i2 = i2';  N.first = false;  N.pass = pass;
end

function s = k_part(q, f)                                                % part of the flux table for the flux f; negative for negative flux
m = (numel(q) - 3)/2;  t = q(3 + m + (1:m));  s = min(max(find(t <= abs(f), 1, 'last'), 1), m - 1);  if f < 0, s = -s; end
end

function [g, i0, f0, m0] = k_line(q, s, h)                              % straight line in part s: i = i0 + (phi - f0)/m0
m = (numel(q) - 3)/2;  a = abs(s);  c = q(3 + (a:a+1));  f = q(3 + m + (a:a+1));  m0 = (f(2) - f(1))/(c(2) - c(1));  i0 = sign(s)*c(1);  f0 = sign(s)*f(1);  g = 0;
if nargin > 2, g = h/(q(1)*m0) + q(2); end
end

function g = z_line(q, on, h, first)                                    % varistor without its terminal resistance
if on, g = 1/q(2); else, g = 1/q(3); end,  if ~first, g = g + q(4)/h; end
end

function S = matrix(N, on)
% Inner nodes: sum of all part currents = 0. One more row for each voltage source, current sensor and transformer.
E = N.E;  n = numel(E);  m = numel(N.node);  h = N.h;  G = zeros(n, 1);  M = cell(n, 1);  row = zeros(1, n);  nb = 0;
Y = zeros(m, m);  B = zeros(m, 0);  D = zeros(0, m);  RJ = zeros(m, 2*n);  RB = zeros(0, 2*n);
for k = 1:n
    a = N.p(k,1);  b = N.p(k,2);  q = E(k).q;  g = 0;
    switch E(k).kind
        case 'R', g = 1/q(1);
        case 'L', if N.first, g = q(3); else, g = 1/(q(2) + q(1)/h) + q(3); end
        case 'C', if N.first, g = 1/q(2); else, g = 1/(q(2) + h/q(1)); end
        case 'K', if N.first, g = q(2); else, g = k_line(q, on(k), h); end
        case {'D', 'T'}, if on(k), g = 1/q(2); else, g = q(3); end
        case 'S', if on(k), g = 1/q(1); else, g = q(2); end
        case 'F', if on(k), g = q(2); else, g = 1/q(1); end
        case 'Z', g = z_line(q, on(k), h, N.first);  g = g/(1 + g*q(5));
        case 'Q', if on(k) >= 2, g = 1/q(1); else, g = q(2); end,  if mod(on(k), 2), g = g + 1/q(5); else, g = g + q(6); end
    end
    G(k) = g;  Y([a b], [a b]) = Y([a b], [a b]) + g*[1 -1; -1 1];  s = zeros(m, 1);  s(a) = 1;  s(b) = s(b) - 1;
    if any(E(k).kind == 'VAX')
        nb = nb + 1;  row(k) = nb;  B(:, nb) = s;  D(nb, :) = s';  RB(nb, :) = 0;
        if E(k).kind == 'V', RB(nb, k) = 1; end
        if E(k).kind == 'X', z = zeros(m, 1);  z(N.two(k,1)) = 1;  z(N.two(k,2)) = z(N.two(k,2)) - 1;  B(:, nb) = s - q(1)*z;  D(nb, :) = (s - q(1)*z)'; end
    elseif E(k).kind == 'M'
        z = zeros(m, 1);  z(N.two(k,1)) = 1;  z(N.two(k,2)) = -1;  mu = q(3)*sqrt(q(1)*q(2));  M{k} = diag(q(6:7));
        if ~N.first, M{k} = M{k} + inv([q(4) 0; 0 q(5)] + [q(1) mu; mu q(2)]/h); end
        Y = Y + [s z]*M{k}*[s z]';  RJ(:, k) = RJ(:, k) - s;  RJ(:, n+k) = RJ(:, n+k) - z;
    elseif E(k).kind ~= 'U', RJ(:, k) = RJ(:, k) - s;
    end
end
f = 1:N.np;  u = N.np+1:m;
A = [Y(u, u) B(u, :); D(:, u) zeros(nb)];  K = A \ [-Y(u, f) RJ(u, :); -D(:, f) RB];
S = struct('K', K, 'G', G, 'M', {M}, 'row', row);
end
