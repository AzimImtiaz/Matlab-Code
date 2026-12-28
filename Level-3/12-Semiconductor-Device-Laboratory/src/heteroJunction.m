function r = heteroJunction(m1, Nd, m2, Na, T, V)
%HETEROJUNCTION  Band diagram of an n-type material 1 on p-type material 2.
%   Anderson's rule (electron affinities) with the depletion approximation.
%   Energies in eV relative to the Fermi level of the p side, x in m.
if nargin < 6, V = 0; end
c = constants();  kT = c.k*T/c.q;  e1 = m1.er*c.e0;  e2 = m2.er*c.e0;
dn = kT*log(m1.Nc(T)/Nd);  dp = kT*log(m2.Nv(T)/Na);
r.dEc = m2.chi - m1.chi;  r.dEv = m1.Eg(T) - m2.Eg(T) - r.dEc;
r.Vbi = (m2.chi + m2.Eg(T) - dp) - (m1.chi + dn);                             % difference of the work functions
U = r.Vbi - V;  if U <= 0, error('heteroJunction:bias', 'The forward voltage must be below the built-in voltage.'); end
r.xn = sqrt(2*e1*e2*Na*U/(c.q*Nd*(e1*Nd + e2*Na)));  r.xp = r.xn*Nd/Na;
r.V1 = c.q*Nd*r.xn^2/(2*e1);  r.V2 = c.q*Na*r.xp^2/(2*e2);                    % U = V1 + V2
r.x = [linspace(-2*r.xn, 0, 400), linspace(0, 2*max(r.xp, r.xn/4), 400)];  n = r.x < 0;  n(400) = true;
bend = zeros(size(r.x));                          % electron energy above the n bulk
bend(n) = c.q*Nd*max(r.x(n) + r.xn, 0).^2/(2*e1);
bend(~n) = U - c.q*Na*max(r.xp - r.x(~n), 0).^2/(2*e2);
r.Ec = V + dn + bend;  r.Ec(~n) = r.Ec(~n) - r.dEc;                           % the step at the interface
r.Ev = r.Ec - m1.Eg(T);  r.Ev(~n) = r.Ec(~n) - m2.Eg(T);
end
