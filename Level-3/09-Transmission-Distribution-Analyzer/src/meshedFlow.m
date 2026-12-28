function r = meshedFlow(f, open_, scale)
%MESHEDFLOW  Load flow with the bus admittance matrix; loops are allowed.
%   Current injection: the reduced matrix is factorised once and the load
%   currents are updated until the voltages settle.
arguments
    f (1,1) struct
    open_ (1,:) double = f.open
    scale (1,1) double {mustBeNonnegative} = 1
end
n = numel(f.S);  use = setdiff(1:numel(f.z), open_);
A = sparse([1:numel(use) 1:numel(use)], [f.from(use); f.to(use)].', [ones(1, numel(use)) -ones(1, numel(use))], numel(use), n);
Y = A.'*diag(sparse(1./f.z(use)))*A;  V0 = f.V/sqrt(3);
K = decomposition(Y(2:n, 2:n));  V = V0*ones(n, 1);
for it = 1:300
    old = V;  V(2:n) = K\(-conj(scale*f.S(2:n)/3./V(2:n)) - Y(2:n, 1)*V0);
    if max(abs(V - old)) < 1e-10*V0, break, end
end
if it == 300, error('meshedFlow:divergence', 'No solution: the load is too large.'); end
I = zeros(numel(f.z), 1);  I(use) = (A*V)./f.z(use);
r.V = V/V0;  r.I = I;  r.loss = 3*sum(abs(I).^2.*real(f.z));  r.iterations = it;
end
