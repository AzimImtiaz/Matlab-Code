function V = pvVoltage(q, I, Vbypass)
%PVVOLTAGE  Module voltage when the current I is forced through it.
%   If the module cannot carry the current, its bypass diode takes over and
%   the voltage is -Vbypass (default 0.6 V).
if nargin < 3, Vbypass = 0.6; end
Vd = q.a*log(max(q.Iph - I, 0)/q.I0 + 1);        % exact without shunt: start above
for k = 1:200
    e = q.I0*exp(Vd/q.a);
    f = q.Iph - (e - q.I0) - Vd/q.Rsh - I;
    step = f./(-e/q.a - 1/q.Rsh);
    step = max(min(step, 5), -5);
    Vd = Vd - step;
    if max(abs(step(:))) < 1e-10, break, end
end
V = max(Vd - I*q.Rs, -Vbypass);
end
