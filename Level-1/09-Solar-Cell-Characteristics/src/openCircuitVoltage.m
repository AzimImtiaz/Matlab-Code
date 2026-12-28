function Voc = openCircuitVoltage(p)
%OPENCIRCUITVOLTAGE Voltage where the cell current is zero, by bisection.
%   With I = 0 the model reduces to Iph - I0*(exp(V/a) - 1) - V/Rsh = 0.
if p.Iph == 0
    Voc = 0;
    return
end
f = @(V) p.Iph - p.I0*(exp(V/p.a) - 1) - V/p.Rsh;
lo = 0;
hi = p.a * log(p.Iph/p.I0 + 1);          % exact answer for infinite Rsh
while hi - lo > 1e-13
    mid = (lo + hi)/2;
    if mid == lo || mid == hi, break; end
    if f(mid) > 0
        lo = mid;
    else
        hi = mid;
    end
end
Voc = (lo + hi)/2;
end
