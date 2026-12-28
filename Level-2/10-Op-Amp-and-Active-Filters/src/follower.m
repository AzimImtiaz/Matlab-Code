function v = follower(a, vin, t)
%FOLLOWER  Output of a voltage follower with limited bandwidth and slew rate.
%   vin(t) is a function handle. The input stage saturates, so that
%   dv/dt = SR*tanh(2*pi*GBW*(vin - v)/SR).
f = @(t, v) a.SR*tanh(2*pi*a.GBW*(vin(t) - v)/a.SR);
[~, v] = ode15s(f, t, vin(t(1)), odeset('RelTol', 1e-7, 'AbsTol', 1e-7, 'MaxStep', (t(end) - t(1))/500));
end
