function r = rtdCurrent(V, p)
%RTDCURRENT  Current density of a resonant tunnelling diode, Tsu-Esaki formula.
%   P with barrier (eV), db, dw (m, barrier and well), EF (eV), mass, T (K).
%   The voltage drops linearly over the structure. Coherent tunnelling only.
c = constants();  kT = c.k*p.T/c.q;  n = 12;      % slices per layer
d = repelem([p.db p.dw p.db]/n, n);  x = cumsum(d) - d/2;  u0 = repelem([p.barrier 0 p.barrier], n);
E = linspace(1e-5, p.EF + max(0.45, 12*kT), 9000);  r.J = zeros(size(V));
for k = 1:numel(V)
    U = [0, u0 - V(k)*x/sum(d), -V(k)];  Tr = transmission(E, d, U, p.mass);
    a = (p.EF - E)/kT;  s = log1p(exp(a)) - log1p(exp(a - V(k)/kT));
    r.J(k) = c.q^2*p.mass*c.m0*kT*c.q/(2*pi^2*c.hbar^3)*trapz(E, Tr.*s);
end
r.E = E;
end
