function r = simulateTracking(m, b, tracker, profile)
%SIMULATETRACKING  PV string, averaged boost converter and a sampled tracker.
%   States: capacitor voltage v, inductor current iL, and the filtered
%   measurements. TRACKER is a function handle [D, s] = f(s, v, i, b).
%   Irradiance is constant within one tracker period.
arguments
    m (1,1) struct
    b (1,1) struct
    tracker (1,1) function_handle
    profile (1,1) struct
end
h = 20e-6;  ns = round(b.Ts/h);  np = round(profile.tEnd/b.Ts);
r = struct('t', (0:np*ns-1)*h, 'v', zeros(1, np*ns), 'i', zeros(1, np*ns), 'iL', zeros(1, np*ns), ...
    'D', zeros(1, np), 'Pmax', zeros(1, np), 'tD', (0:np-1)*b.Ts);
s = [];  D = b.D0;
c = stringCurve(m, profile.G(0), profile.T(0));
x = [c.Voc; 0; c.Voc; 0];                        % starts at open circuit
last = [];
for p = 1:np
    now = {profile.G(r.tD(p)), profile.T(r.tD(p))};
    if ~isequal(now, last), c = stringCurve(m, now{:});  last = now; end
    r.D(p) = D;  r.Pmax(p) = c.Pmp;
    [x, V, I, J] = advance(x, D, c.I, c.dV, b, h, ns);
    k = (p-1)*ns + (1:ns);
    r.v(k) = V;  r.i(k) = I;  r.iL(k) = J;
    [D, s] = tracker(s, x(3), x(4), b);
end
r.P = r.v.*r.i;
r.Pavailable = repelem(r.Pmax, ns);
r.efficiency = sum(r.P)/sum(r.Pavailable);
r.Pbus = b.Vbus*(1 - repelem(r.D, ns)).*r.iL;
end

function [x, V, I, J] = advance(x, D, table, dV, b, h, ns)
V = zeros(1, ns);  I = V;  J = V;
q = [b.C, b.L, b.rL + D*b.Ron, (1 - D)*(b.Vbus + b.Vd), b.tau];
for k = 1:ns
    V(k) = x(1);  I(k) = lookup(table, dV, x(1));  J(k) = x(2);
    k1 = rates(x, table, dV, q);
    k2 = rates(x + h/2*k1, table, dV, q);
    k3 = rates(x + h/2*k2, table, dV, q);
    k4 = rates(x + h*k3, table, dV, q);
    x = x + h/6*(k1 + 2*k2 + 2*k3 + k4);
    x(2) = max(x(2), 0);                         % the diode blocks reverse current
end
end

function dx = rates(x, table, dV, q)
i = lookup(table, dV, x(1));
iL = max(x(2), 0);
slope = (x(1) - q(3)*iL - q(4))/q(2);
if x(2) <= 0, slope = max(slope, 0); end         % diode off until v exceeds the switch node
dx = [(i - iL)/q(1)
      slope
      (x(1) - x(3))/q(5)
      (i - x(4))/q(5)];
end

function i = lookup(table, dV, v)
u = v/dV + 1;
if u <= 1, i = table(1);
elseif u >= numel(table), i = table(end) + (u - numel(table))*(table(end) - table(end-1));   % extrapolate
else, k = floor(u);  i = table(k) + (u - k)*(table(k+1) - table(k)); end
end
