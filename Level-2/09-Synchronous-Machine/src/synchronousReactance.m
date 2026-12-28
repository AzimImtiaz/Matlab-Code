function x = synchronousReactance(g)
%SYNCHRONOUSREACTANCE  Reactance per phase from open- and short-circuit tests [ohm].
x.unsaturated = g.airGap/sqrt(3)/g.scc;         % both lines at the same field current
x.saturated   = g.V/sqrt(3)/(g.scc*g.IfRated);  % at the field current for rated voltage
x.base = g.V^2/g.S;
x.scr  = g.IfRated*g.scc/g.I;                   % short-circuit ratio
end
