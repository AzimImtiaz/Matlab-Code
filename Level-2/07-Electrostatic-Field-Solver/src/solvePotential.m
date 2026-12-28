function s = solvePotential(g)
%SOLVEPOTENTIAL  Potential, field, energy and electrode charge per metre.
%   s.V potential at nodes, s.Ex and s.Ey field in the cells [V/m],
%   s.W stored energy [J/m], s.q charge of every node [C/m].
if ~any(g.fixed(:))
    error('solvePotential:floating', 'At least one node needs a fixed potential.');
end
[A, b] = assembleSystem(g);
k = g.fixed(:);
V = g.V(:);
V(~k) = A(~k, ~k)\(b(~k) - A(~k, k)*V(k));
s.q = reshape(A*V - b, size(g.V));              % non-zero only at fixed nodes
s.W = 0.5*(V.'*A*V);
s.V = reshape(V, size(g.V));
d1 = diff(s.V, 1, 2);  d2 = diff(s.V, 1, 1);
s.Ex = -(d1(1:end-1,:) + d1(2:end,:))/(2*g.h);
s.Ey = -(d2(:,1:end-1) + d2(:,2:end))/(2*g.h);
s.E = hypot(s.Ex, s.Ey);
end
