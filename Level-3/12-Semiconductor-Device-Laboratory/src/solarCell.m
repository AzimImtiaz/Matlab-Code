function r = solarCell(p, G, T)
%SOLARCELL  Current-voltage curve of a cell, one-diode model with Rs and Rsh.
%   P with Isc (A at 1000 W/m^2, 25 degC), I0 (A at 25 degC), n, Rs, Rsh (ohm),
%   area (m^2), alpha (1/K, current). G in W/m^2, T in K. The junction voltage
%   is the parameter, so no equation must be solved.
arguments
    p (1,1) struct
    G (1,1) double {mustBeNonnegative} = 1000
    T (1,1) double {mustBePositive} = 298.15
end
c = constants();  s = material('Si');  Vt = c.k*T/c.q;  Tr = 298.15;
Iph = p.Isc*G/1000*(1 + p.alpha*(T - Tr));
I0 = p.I0*(s.ni(T)/s.ni(Tr))^(2/p.n);
Vj = linspace(-0.05, p.n*Vt*log(max(Iph, 1e-9)/I0 + 1) + 0.02, 20001);
I = Iph - I0*expm1(Vj/(p.n*Vt)) - Vj/p.Rsh;  V = Vj - I*p.Rs;
k = V >= 0 & I >= 0;  r.V = V(k);  r.I = I(k);
r.Isc = interp1(V, I, 0);  r.Voc = interp1(I, V, 0);  [r.Pmax, m] = max(V.*I);
r.Vmp = V(m);  r.Imp = I(m);  r.FF = r.Pmax/(r.Voc*r.Isc);  r.efficiency = r.Pmax/(max(G, eps)*p.area);
end
