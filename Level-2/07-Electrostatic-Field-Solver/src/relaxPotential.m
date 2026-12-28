function [V, change] = relaxPotential(g, omega, tol, maxSweeps)
%RELAXPOTENTIAL  Successive over-relaxation (SOR), red-black ordering.
%   For uniform permittivity and a fully fixed boundary. omega = 1 is
%   Gauss-Seidel. change(k) is the largest update in sweep k.
V = g.V;
[ny, nx] = size(V);
[J, I] = meshgrid(1:nx, 1:ny);
source = g.rho*g.h^2/(g.e0*g.er(1));
colour = {mod(I + J, 2) == 0 & ~g.fixed, mod(I + J, 2) == 1 & ~g.fixed};
change = zeros(maxSweeps, 1);
for k = 1:maxSweeps
    for c = 1:2
        m = zeros(ny, nx);
        m(2:end-1, 2:end-1) = (V(1:end-2, 2:end-1) + V(3:end, 2:end-1) + ...
            V(2:end-1, 1:end-2) + V(2:end-1, 3:end) + source(2:end-1, 2:end-1))/4;
        d = omega*(m - V).*colour{c};
        V = V + d;
        change(k) = max(change(k), max(abs(d(:))));
    end
    if change(k) < tol, change = change(1:k); return, end
end
end
