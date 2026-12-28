function r = simulateBuildUp(g, Rf, n, tEnd, Er)
%SIMULATEBUILDUP  Unloaded shunt generator starting from residual flux.
%   State: field flux linkage lambda.  d(lambda)/dt = E(If) - (Rf + Ra)*If
%   tEnd may also be a vector of output times starting at 0.
%   The flux saturates with the same curve as the voltage:
%       lambda = Lf*b*If/(b + If)   =>   If = b*lambda/(Lf*b - lambda)
if nargin > 4, g.Er = Er; end
If = @(lam) g.b*lam./(g.Lf*g.b - lam);
f = @(~, lam) openCircuitVoltage(g, If(lam), n) - (Rf + g.Ra)*If(lam);
if isscalar(tEnd), tEnd = [0 tEnd]; end
[r.t, lam] = ode45(f, tEnd, 0, odeset('RelTol', 1e-8, 'AbsTol', 1e-9, 'MaxStep', 0.01));
r.If = If(lam);
r.V  = Rf*r.If;
end
