function r = radialFlow(f, open_, scale, shunt)
%RADIALFLOW  Backward/forward sweep for a radial feeder with constant power.
%   OPEN_ lists the open branches, SCALE multiplies the load, SHUNT is a
%   33x1 vector of capacitor powers in var at rated voltage.
%   r.V phase voltages (p.u.), r.I branch currents (A), r.loss total loss (W).
arguments
    f (1,1) struct
    open_ (1,:) double = f.open
    scale (1,1) double {mustBeNonnegative} = 1
    shunt (:,1) double = zeros(numel(f.S), 1)
end
n = numel(f.S);  use = setdiff(1:numel(f.z), open_);
if numel(use) ~= n - 1, error('radialFlow:tree', 'A radial network needs exactly %d closed branches.', n - 1); end
parent = zeros(1, n);  branch = zeros(1, n);  order = 1;  k = 1;              % breadth-first tree
while k <= numel(order)
    b = order(k);  k = k + 1;
    for j = use(f.from(use) == b | f.to(use) == b)
        c = f.from(j) + f.to(j) - b;
        if c ~= parent(b) && ~any(order == c), parent(c) = b;  branch(c) = j;  order(end+1) = c; end %#ok<AGROW>
    end
end
if numel(order) ~= n, error('radialFlow:tree', 'Some buses have no supply or a loop exists.'); end
V0 = f.V/sqrt(3);  V = V0*ones(n, 1);  I = zeros(numel(f.z), 1);
for it = 1:200
    J = conj(scale*f.S/3./V) + 1i*(shunt/3/V0^2).*V;                          % load and capacitor currents
    old = V;
    for b = order(end:-1:2), I(branch(b)) = J(b);  J(parent(b)) = J(parent(b)) + J(b); end
    for b = order(2:end), V(b) = V(parent(b)) - f.z(branch(b))*I(branch(b)); end
    if max(abs(V - old)) < 1e-9*V0, break, end
end
if it == 200 || any(~isfinite(V)), error('radialFlow:divergence', 'No solution: the load is too large.'); end
r.V = V/V0;  r.I = I;  r.loss = 3*sum(abs(I).^2.*real(f.z));  r.iterations = it;  r.parent = parent;
r.supply = 3*V0*conj(J(1));
end
