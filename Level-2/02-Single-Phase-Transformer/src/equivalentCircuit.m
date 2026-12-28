function c = equivalentCircuit(d)
%EQUIVALENTCIRCUIT  Circuit parameters from the open- and short-circuit tests.
%   All impedances are in ohms referred to the high-voltage side. Fields
%   ending in _pu are per unit on the transformer's own rating.
c.d = d;
c.a = d.VH/d.VL;                                % turns ratio
c.I = d.S/d.VH;                                 % rated current, HV side [A]
c.Zbase = d.VH^2/d.S;
c.w = 2*pi*d.f;

% Open circuit: the current is small, so the series drop is neglected and
% the readings belong to the shunt branch Rc || jXm (then refer LV -> HV).
Q = sqrt((d.oc.V*d.oc.I)^2 - d.oc.P^2);
c.Rc = c.a^2*d.oc.V^2/d.oc.P;
c.Xm = c.a^2*d.oc.V^2/Q;
c.Zm = 1/(1/c.Rc + 1/(1i*c.Xm));

% Short circuit: the voltage is small, so the shunt branch is neglected and
% the readings belong to the series impedance.
c.Req = d.sc.P/d.sc.I^2;
c.Xeq = sqrt((d.sc.V/d.sc.I)^2 - c.Req^2);

% The tests give only the sum of the two windings. Equal halves are assumed.
c.Z1 = (c.Req + 1i*c.Xeq)/2;
c.Z2 = c.Z1;

for f = {'Req', 'Xeq', 'Rc', 'Xm'}
    c.([f{1} '_pu']) = c.(f{1})/c.Zbase;
end
end
