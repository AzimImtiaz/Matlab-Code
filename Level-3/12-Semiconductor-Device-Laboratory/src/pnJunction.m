function j = pnJunction(Na, Nd, T, options)
%PNJUNCTION  Abrupt silicon junction, depletion approximation and Shockley theory.
%   NA, ND in m^-3. Options: tau (s), area (m^2). Functions of the junction
%   voltage V: j.W, j.C, j.Emax, j.Idiff, j.Irec, j.I (with avalanche).
arguments
    Na (1,1) double {mustBePositive}
    Nd (1,1) double {mustBePositive}
    T (1,1) double {mustBePositive} = 300
    options.tau (1,1) double {mustBePositive} = 1e-6
    options.area (1,1) double {mustBePositive} = 1e-6
end
c = constants();  m = material('Si');  e = m.er*c.e0;  A = options.area;  tau = options.tau;
j.Vt = c.k*T/c.q;  j.ni = m.ni(T);  j.Vbi = j.Vt*log(Na*Nd/j.ni^2);
j.W = @(V) sqrt(2*e/c.q*(1/Na + 1/Nd)*max(j.Vbi - V, 0));
j.xn = @(V) j.W(V)*Na/(Na + Nd);  j.xp = @(V) j.W(V)*Nd/(Na + Nd);
j.Emax = @(V) 2*(j.Vbi - V)./j.W(V);  j.C = @(V) e*A./j.W(V);
j.Dn = mobility('n', Na, T)*j.Vt;  j.Dp = mobility('p', Nd, T)*j.Vt;          % minority carriers, Einstein relation
j.Ln = sqrt(j.Dn*tau);  j.Lp = sqrt(j.Dp*tau);
j.Is = c.q*A*j.ni^2*(j.Dn/(j.Ln*Na) + j.Dp/(j.Lp*Nd));
NB = Na*Nd/(Na + Nd)*1e-6;                        % effective doping, cm^-3
j.BV = 60*(m.Eg(T)/1.1)^1.5*(NB/1e16)^-0.75;      % Sze: abrupt junction, avalanche
j.Idiff = @(V) j.Is*expm1(V/j.Vt);
j.Irec = @(V) c.q*A*j.ni*j.W(V)/(2*tau).*expm1(V/(2*j.Vt));
M = @(V) 1./max(1 - (max(-V, 0)/j.BV).^4, 1e-9);
j.I = @(V) (j.Idiff(V) + j.Irec(V)).*M(V);
end
