function r = simulateSwing(m, E, load_, D, tSpan)
%SIMULATESWING  Load angle of the motor after a change of load torque.
%   load_(t) torque [N m], D damping torque [N m s/rad]. The electrical side
%   is taken as always settled.   J*dw/dt = T - Tload + D*(ws - w)
ws = 2*pi*m.f/m.p;
Tmax = 3*m.V*E/(m.Xs*ws);
f = @(t, x) [m.p*(ws - x(2)); (Tmax*sin(x(1)) - load_(t) + D*(ws - x(2)))/m.J];
if isscalar(tSpan), tSpan = [0 tSpan]; end
[r.t, x] = ode45(f, tSpan, [asin(load_(0)/Tmax); ws], ...
    odeset('RelTol', 1e-9, 'AbsTol', 1e-9, 'MaxStep', 5e-3));
r.delta = x(:,1);
r.w = x(:,2);
end
