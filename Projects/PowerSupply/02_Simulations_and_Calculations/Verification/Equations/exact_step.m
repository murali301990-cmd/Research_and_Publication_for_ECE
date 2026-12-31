function f = exact_step(num, den, h)
%EXACT_STEP  Transfer function num(s)/den(s) as x[n+1] = A*x[n] + B*u[n], y[n] = C*x[n]. Exact when u is constant during the step h.
n = numel(den) - 1;  a = den/den(1);  b = [zeros(1, n + 1 - numel(num)) num]/den(1);  assert(b(1) == 0, 'the output must not depend on the input of the same step');
F = [-a(2:end); eye(n-1, n)];  G = [1; zeros(n-1, 1)];  X = expm([F G; zeros(1, n+1)]*h);
f = struct('A', X(1:n, 1:n), 'B', X(1:n, end), 'C', b(2:end));
end
