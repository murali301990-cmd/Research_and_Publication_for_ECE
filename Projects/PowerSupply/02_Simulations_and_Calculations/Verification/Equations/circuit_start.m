function N = circuit_start(parts, ports, h)
%CIRCUIT_START  Prepares the circuit of one module for circuit_step.
%   parts  one row for each part: name, kind, node +, node -, values. Kinds and their equations:
%     'R'   R              i = v/R
%     'L'   L r g i0       v = r*iL + L*diL/dt,   i = iL + g*v
%     'K'   N G i0, tables i and phi   v = N*dphi/dt,   iL = table(phi),   i = iL + G*v           (choke whose inductance falls with the current)
%     'C'   C r v0         v = vc + r*i,          i = C*dvc/dt
%     'D'   Vf Ron Goff    v > Vf: i = (v - Vf*(1 - Ron*Goff))/Ron,  else i = Goff*v
%     'S'   Rc Go limit    command > limit: i = v/Rc,  else i = Go*v                                  (command)
%     'F'   Rc Go I2t In   i = v/Rc until the integral of i^2 (only while |i| > In) reaches I2t, then i = Go*v
%     'Z'   Vc Ron Roff C Rs  w = v - Rs*i;  |w| <= Vc: i = w/Roff,  else i = (w -+ Vc)/Ron +- Vc/Roff,  plus C*dw/dt   (varistor)
%     'Q'   Rds Goff Vth Vfd Rd Gd   channel v/Rds or Goff*v, plus body diode from node - to node +   (gate voltage)
%     'T'   Vf Ron Goff Vgt Ih       on when v > Vf and gate > Vgt, stays on while v > Vf            (gate voltage; the model shows no effect of Ih)
%     'I'                  i = command     'V'  v = command     'A'  current sensor, v = 0     'U'  voltage sensor, i = 0
%     'X'   n, node + -    ideal transformer: v1 = n*v2, i2 = -n*i1     'M'  L1 L2 k r1 r2 g1 g2, node + -   coupled windings
%   ports  names of the nodes with a given potential.   h  time step, s (Backward Euler)
E = struct('name', parts(:,1), 'kind', parts(:,2), 'a', parts(:,3), 'b', parts(:,4), 'q', parts(:,5));
node = ports(:)';  two = zeros(numel(E), 2);  p = zeros(numel(E), 2);
for k = 1:numel(E)
    w = {E(k).a, E(k).b};  if any(E(k).kind == 'XM'), w = [w E(k).q(end-1:end)];  E(k).q = E(k).q(1:end-2); end
    for j = 1:numel(w), if ~any(strcmp(node, w{j})), node{end+1} = w{j}; end, end %#ok<AGROW>
    p(k, :) = [find(strcmp(node, w{1})) find(strcmp(node, w{2}))];  if numel(w) > 2, two(k, :) = [find(strcmp(node, w{3})) find(strcmp(node, w{4}))]; end
    if iscell(E(k).q), E(k).q = [E(k).q{:}]; end
end
n = numel(E);  N = struct('E', E, 'node', {node}, 'np', numel(ports), 'p', p, 'two', two, 'h', h, 'first', true, 'on', zeros(1, n), 'x', zeros(n, 2), 'v', zeros(1, n), 'i', zeros(1, n), 'v2', zeros(1, n), 'i2', zeros(1, n), 'e', zeros(1, numel(node)), 'inv', containers.Map());
for k = 1:n, if E(k).kind == 'L', N.x(k, 1) = E(k).q(4); elseif E(k).kind == 'K', N.x(k, 1) = E(k).q(3);  N.on(k) = 1; elseif E(k).kind == 'C', N.x(k, 1) = E(k).q(3); end, end
end
