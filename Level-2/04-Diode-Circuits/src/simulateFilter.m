function r = simulateFilter(p, C, loadCurrent, tEnd)
%SIMULATEFILTER  Bridge rectifier with reservoir capacitor, starting empty.
%   loadCurrent is a function of the capacitor voltage, e.g. @(v) v/100.
%       C*dv/dt = i(|vs| - v) - loadCurrent(v)
%   The shortest time constant is Rs*C (50 us at 100 uF), so 10 us steps are safe.
vs = @(t) p.Vm*sin(2*pi*p.f*t);
charge = @(t, v) max(diodeCurrent(p, abs(vs(t)) - v, p.Rs, 2), 0);
f = @(t, v) (charge(t, v) - loadCurrent(v))/C;
h = min(1e-5, p.Rs*C/4);
[r.t, r.v] = rungeKutta4(f, tEnd, h);
r.i = charge(r.t, r.v);                         % rectifier current [A]
last = r.t >= tEnd - 1/p.f;                     % final mains cycle
r.vMax = max(r.v(last));
r.vMin = min(r.v(last));
r.vMean = trapz(r.t(last), r.v(last))/(r.t(end) - r.t(find(last, 1)));
r.iPeak = max(r.i(last));
r.iSurge = max(r.i);
end
