function r = terminalVoltage(g, connection, Ia, varargin)
%TERMINALVOLTAGE  Terminal voltage against armature current.
%   connection  'separate'  constant field current (field supply 230 V)
%               'shunt'     field across the armature
%               'compound'  long shunt with a cumulative series field
%   Name-value options: n [rpm], Rf [ohm], Nr (series/shunt turns ratio).
%   r.V is the normal operating voltage, NaN beyond the largest possible
%   current. r.Vlow is the second solution at the same current: a shunt
%   machine reaches it when the load resistance is reduced past breakdown.
%   r.I is the load current.
%
%   With x the effective field current, x = V/Rf + m*Ia, the two equations
%       V = E(x) - R*Ia   and   E(x) = k*(Er + a*x/(b + x))
%   reduce to a quadratic in x, so no iteration is needed.
o = struct('n', g.n0, 'Rf', g.Rf, 'Nr', 0.006);
for i = 1:2:numel(varargin), o.(varargin{i}) = varargin{i+1}; end
k = o.n/g.n0;
R = g.Ra;
m = -g.kAR;
switch connection
    case 'separate'
        If = g.V/o.Rf;
        r.V = openCircuitVoltage(g, If + m*Ia, o.n) - R*Ia;
        r.Vlow = nan(size(Ia));
        r.I = Ia;
        r.If = If*ones(size(Ia));
        return
    case 'shunt'
    case 'compound'
        R = g.Ra + g.Rs;
        m = o.Nr - g.kAR;
    otherwise
        error('terminalVoltage:connection', 'Unknown connection "%s".', connection);
end
% Rf*(x - m*Ia) + R*Ia - k*Er = k*a*x/(b + x), multiplied by (b + x)
c = (R - o.Rf*m)*Ia - k*g.Er;
B = o.Rf*g.b + c - k*g.a;
D = B.^2 - 4*o.Rf*g.b*c;
D(D < 0) = NaN;
xHigh = (-B + sqrt(D))/(2*o.Rf);
xLow  = (-B - sqrt(D))/(2*o.Rf);
r.V    = o.Rf*(xHigh - m*Ia);
r.Vlow = o.Rf*(xLow - m*Ia);
r.V(r.V < 0) = NaN;
r.Vlow(r.Vlow < 0) = NaN;
r.If = r.V/o.Rf;
r.I  = Ia - r.If;
end
