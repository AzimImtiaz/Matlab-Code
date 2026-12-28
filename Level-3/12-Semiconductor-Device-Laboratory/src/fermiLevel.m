function r = fermiLevel(m, T, Nd, Na, options)
%FERMILEVEL  Fermi level and carrier densities from charge neutrality.
%   n + Na- = p + Nd+ is solved for EF. Energies in eV above the valence band
%   edge. Options: Ed, Ea ionisation energies (eV), full (complete ionisation).
arguments
    m (1,1) struct
    T double {mustBePositive}
    Nd (1,1) double {mustBeNonnegative} = 0
    Na (1,1) double {mustBeNonnegative} = 0
    options.Ed (1,1) double = 0.045
    options.Ea (1,1) double = 0.045
    options.full (1,1) logical = false
end
r = struct('EF', zeros(size(T)), 'n', zeros(size(T)), 'p', zeros(size(T)));
for k = 1:numel(T)
    kT = 8.617333262e-5*T(k);  Eg = m.Eg(T(k));  Nc = m.Nc(T(k));  Nv = m.Nv(T(k));
    n = @(E) Nc*fermiHalf((E - Eg)/kT);  p = @(E) Nv*fermiHalf(-E/kT);
    if options.full, dp = @(E) Nd;  am = @(E) Na;
    else                                          % degeneracy 2 for donors, 4 for acceptors
        dp = @(E) Nd/(1 + 2*exp((E - Eg + options.Ed)/kT));  am = @(E) Na/(1 + 4*exp((options.Ea - E)/kT));
    end
    f = @(E) p(E) + dp(E) - n(E) - am(E);         % falls monotonically with E
    lo = -0.5;  hi = Eg + 0.5;
    for i = 1:60, E = (lo + hi)/2;  if f(E) > 0, lo = E; else, hi = E; end, end
    r.EF(k) = E;  r.n(k) = n(E);  r.p(k) = p(E);
end
end
