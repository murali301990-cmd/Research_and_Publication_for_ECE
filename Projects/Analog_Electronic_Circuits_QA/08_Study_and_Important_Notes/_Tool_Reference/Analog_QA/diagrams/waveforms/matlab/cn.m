function cn(mdl, b1, p1, b2, p2)
%CN Connect two physical (Simscape) ports, e.g. cn(m,'R1','L1','C1','R1').
%   Port codes: L<n> = LConn(n), R<n> = RConn(n).
%   Resistor, Capacitor, Inductor, DC source:  L1 = +,  R1 = -.
%   Controlled sources, sensors, Switch:       R1 = control/output signal,
%                                              L1 = +,  R2 = -.
%   (A Controlled Current Source pushes its current out of L1.)
%   Variable Resistor with thermal port:       L1 = R input, L2 = +, R1 = -, L3 = H.
add_line(mdl, porthandle([mdl '/' b1], p1), porthandle([mdl '/' b2], p2));
end

function h = porthandle(b, p)
P = get_param(b, 'PortHandles');
k = str2double(p(2:end));
switch p(1)
    case 'L', h = P.LConn(k);
    case 'R', h = P.RConn(k);
end
end
