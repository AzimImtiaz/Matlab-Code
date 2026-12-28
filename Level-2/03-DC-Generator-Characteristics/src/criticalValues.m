function c = criticalValues(g)
%CRITICALVALUES  Limits for self-excitation, residual voltage neglected.
%   A shunt generator builds up only if the field-resistance line is less
%   steep than the start of the open-circuit curve, dE/dIf = (n/n0)*a/b.
slope = g.a/g.b;
c.Rcritical = slope - g.Ra;               % total Rf at rated speed      [ohm]
c.nCritical = g.n0*(g.Rf + g.Ra)/slope;   % speed for the present Rf     [rpm]
end
