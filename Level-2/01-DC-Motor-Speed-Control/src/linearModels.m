function g = linearModels(p, c)
%LINEARMODELS  Transfer functions (Control System Toolbox).
%   g.speedPerVolt  w/V of the motor, Coulomb friction ignored
%   g.speedLoop     open-loop transfer function of the speed loop
s = tf('s');
g.speedPerVolt = p.K/((p.La*s + p.Ra)*(p.J*s + p.B) + p.K^2);
if nargin > 1
    g.speedLoop = (c.Kpw + c.Kiw/s) * c.wci/(s + c.wci) * p.K/(p.J*s + p.B);
end
end
