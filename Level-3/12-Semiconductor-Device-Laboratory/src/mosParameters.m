function m = mosParameters(Na, tox, W, L, options)
%MOSPARAMETERS  Threshold and gain of an n-channel MOSFET on silicon.
%   NA substrate doping (m^-3), TOX, W, L in m, n+ polysilicon gate. Options:
%   Qox oxide charge (C/m^2), mobility (m^2/Vs), lambda (1/V), T (K).
%   m.Vth(VSB) includes the body effect.
arguments
    Na (1,1) double {mustBePositive}
    tox (1,1) double {mustBePositive}
    W (1,1) double {mustBePositive}
    L (1,1) double {mustBePositive}
    options.Qox (1,1) double = 0
    options.mobility (1,1) double {mustBePositive} = 0.05
    options.lambda (1,1) double {mustBeNonnegative} = 0.05
    options.T (1,1) double {mustBePositive} = 300
end
c = constants();  s = material('Si');  T = options.T;
m.Vt = c.k*T/c.q;  m.phiF = m.Vt*log(Na/s.ni(T));  m.Cox = 3.9*c.e0/tox;
m.VFB = -(s.Eg(T)/2 + m.phiF) - options.Qox/m.Cox;
m.gamma = sqrt(2*c.q*s.er*c.e0*Na)/m.Cox;
m.Vth = @(VSB) m.VFB + 2*m.phiF + m.gamma*sqrt(2*m.phiF + VSB);
m.n = 1 + m.gamma/(2*sqrt(2*m.phiF));  m.swing = m.n*m.Vt*log(10);
m.K = options.mobility*(T/300)^-1.5*m.Cox*W/L;  m.lambda = options.lambda;
end
