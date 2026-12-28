function r = simulateFilter(p, C, loadCurrent, tEnd)
%SIMULATEFILTER  Bridge rectifier with reservoir capacitor, starting empty.
%   loadCurrent is a function of the capacitor voltage, e.g. @(v) v/100.
%       C*dv/dt = i(|vs| - v) - loadCurrent(v)
vs = @(t) p.Vm*sin(2*pi*p.f*t);
charge = @(t, v) max(diodeCurrent(p, abs(vs(t)) - v, p.Rs, 2), 0);
f = @(t, v) (charge(t, v) - loadCurrent(v))/C;
opt = odeset('RelTol', 1e-6, 'AbsTol', 1e-7, 'MaxStep', 5e-5);
[r.t, r.v] = ode23t(f, [0 tEnd], 0, opt);
r.i = charge(r.t, r.v);                         % rectifier current [A]
last = r.t >= tEnd - 1/p.f;                     % final mains cycle
r.vMax = max(r.v(last));
r.vMin = min(r.v(last));
r.vMean = trapz(r.t(last), r.v(last))/(r.t(end) - r.t(find(last, 1)));
r.iPeak = max(r.i(last));
r.iSurge = max(r.i);
end
