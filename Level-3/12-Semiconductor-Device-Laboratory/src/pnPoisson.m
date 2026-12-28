function r = pnPoisson(Na, Nd, T, Vr, points)
%PNPOISSON  Numerical solution of Poisson's equation for a silicon junction.
%   VR reverse voltage (V >= 0). Newton's method with finite differences. Both
%   quasi-Fermi levels are constant, which is accurate for zero and reverse bias.
%   r.x (0 at the junction, n side positive), r.phi, r.E, r.n, r.p, r.rho.
arguments
    Na (1,1) double {mustBePositive}
    Nd (1,1) double {mustBePositive}
    T (1,1) double {mustBePositive} = 300
    Vr (1,1) double {mustBeNonnegative} = 0
    points (1,1) double {mustBeInteger, mustBeGreaterThan(points, 50)} = 4001
end
c = constants();  j = pnJunction(Na, Nd, T);  e = material('Si').er*c.e0;  Vt = j.Vt;  ni = j.ni;
debye = sqrt(e*Vt/c.q/min(Na, Nd));
x = linspace(-j.xp(-Vr) - 12*debye, j.xn(-Vr) + 12*debye, points).';  h = x(2) - x(1);
N = Nd*(x > 0) - Na*(x < 0);
left = -Vt*asinh(Na/(2*ni));  right = Vt*asinh(Nd/(2*ni)) + Vr;
xp = j.xp(-Vr);  xn = j.xn(-Vr);  D = right - left;                           % start: depletion approximation
phi = left + D*(max(min(x + xp, xp), 0)).^2/(xp*(xp + xn));
k = x > 0;  phi(k) = right - D*(max(xn - x(k), 0)).^2/(xn*(xp + xn));
i = 2:points-1;  L = spdiags([1 -2 1].*ones(points-2, 1), 0:2, points-2, points)/h^2;
for it = 1:60
    n = ni*exp((phi - Vr)/Vt);  p = ni*exp(-phi/Vt);  rho = c.q*(p - n + N);
    F = L*phi + rho(i)/e;
    J = L(:, i) - spdiags(c.q*(n(i) + p(i))/(e*Vt), 0, points-2, points-2);
    d = -J\F;  phi(i) = phi(i) + d;
    if max(abs(d)) < 1e-10, break, end
end
if it == 60, error('pnPoisson:convergence', 'Newton iteration did not converge.'); end
r = struct('x', x, 'phi', phi, 'E', -gradient(phi, h), 'n', ni*exp((phi - Vr)/Vt), 'p', ni*exp(-phi/Vt), 'iterations', it);
r.rho = c.q*(r.p - r.n + N);
end
