function Imax = maximumArmatureCurrent(g)
%MAXIMUMARMATURECURRENT  Largest armature current of the shunt generator.
%   Beyond it the quadratic in terminalVoltage has no real root:
%   B^2 = 4*Rf*b*c with B = Rf*b - a + c, solved here for c.
q = g.Rf*g.b;
c = (sqrt(g.a) - sqrt(q))^2;              % smaller root of (q - a + c)^2 = 4qc
Imax = (c + g.Er)/(g.Ra + g.Rf*g.kAR);
end
