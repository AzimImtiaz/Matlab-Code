function T = transmission(E, d, U, mass)
%TRANSMISSION  Tunnelling probability through layers of constant potential.
%   E energies in eV, D thickness of the inner layers in m, U potential in eV of
%   [left contact, layers, right contact], MASS effective mass (relative).
%   psi and psi'/m are continuous, so the problem has the form of a chain of
%   transmission lines with the "admittance" k/m.
c = constants();  E = E(:).';  k = @(u) sqrt(2*mass*c.m0*c.q*(E - u) + 0i)/c.hbar;  T = zeros(size(E));
Y = k(U(end));
for i = numel(d):-1:1
    y = k(U(i+1));  y(abs(y) < 1) = 1;            % avoids 0/0 when E equals the potential
    C = cos(y*d(i));  S = sin(y*d(i));  Y = y.*(Y.*C - 1i*y.*S)./(y.*C - 1i*Y.*S);
end
y = k(U(1));  ok = E > U(1) & E > U(end);  r = (y(ok) - Y(ok))./(y(ok) + Y(ok));
T(ok) = max(1 - abs(r).^2, 0);
end
