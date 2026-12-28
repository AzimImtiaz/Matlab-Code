function r = simulateWien(w, t, vStart)
%SIMULATEWIEN  Oscillator with an ideal op-amp, starting from vStart [V].
%   States: voltage of the series capacitor and voltage at the + input.
out = @(v) v + v/w.Rg*w.Rf1 + limiterVoltage(w, v/w.Rg);
T = w.R*w.C;
f = @(t, x) [out(x(2)) - x(1) - x(2); out(x(2)) - x(1) - 2*x(2)]/T;
[r.t, x] = ode45(f, t, [out(vStart) - vStart; vStart], odeset('RelTol', 1e-8, 'AbsTol', 1e-9));
r.vp = x(:,2);
r.vo = out(r.vp);
end
