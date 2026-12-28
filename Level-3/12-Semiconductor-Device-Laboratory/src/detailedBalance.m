function r = detailedBalance(Eg, Ts, T)
%DETAILEDBALANCE  Shockley-Queisser limit of a single junction.
%   The sun is a black body at TS, scaled to 1000 W/m^2 (no AM1.5 data).
%   The cell emits only radiation from its front side at the temperature T.
arguments
    Eg double {mustBePositive}
    Ts (1,1) double {mustBePositive} = 6000
    T (1,1) double {mustBePositive} = 300
end
c = constants();  kTs = c.k*Ts/c.q;  Vt = c.k*T/c.q;
flux = @(E) 2*pi*c.q^3*E.^2/(c.h^3*c.c^2);        % photons per (m^2 s eV), without the occupation factor
power = 1000/(5.670374419e-8*Ts^4);               % scale of the solar spectrum
r.J = zeros(size(Eg));  r.Voc = r.J;  r.efficiency = r.J;
for k = 1:numel(Eg)
    r.J(k) = c.q*power*integral(@(E) flux(E)./expm1(E/kTs), Eg(k), 40*kTs + Eg(k));
    J0 = c.q*integral(@(E) flux(E).*exp(-E/Vt), Eg(k), Eg(k) + 40*Vt);
    r.Voc(k) = Vt*log(r.J(k)/J0 + 1);  V = linspace(0, r.Voc(k), 2001);
    r.efficiency(k) = max(V.*(r.J(k) - J0*expm1(V/Vt)))/1000;
end
end
