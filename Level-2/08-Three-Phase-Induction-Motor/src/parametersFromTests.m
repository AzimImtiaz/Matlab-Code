function p = parametersFromTests(t, fRated)
%PARAMETERSFROMTESTS  Equivalent circuit by the usual hand method.
%   No load:      rotor branch open, so |Z| is taken as X1 + Xm.
%   Locked rotor: magnetising branch neglected; X scaled to rated frequency
%                 and divided equally (design A motor).
Xnl = t.noLoad.V/(sqrt(3)*t.noLoad.I);
Zlr = t.locked.V/(sqrt(3)*t.locked.I);
Rlr = t.locked.P/(3*t.locked.I^2);
Xlr = sqrt(Zlr^2 - Rlr^2)*fRated/t.locked.f;
p.R1 = t.R1;
p.X1 = Xlr/2;
p.X2 = Xlr/2;
p.R2 = Rlr - t.R1;
p.Xm = Xnl - p.X1;
end
