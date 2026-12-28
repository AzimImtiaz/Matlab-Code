function m = maximumPowerPoint(p)
%MAXIMUMPOWERPOINT Voltage, current, power and fill factor at maximum power.
%   P(V) = V*I(V) has a single peak between 0 and Voc. Golden-section search
%   shrinks the interval around the peak using only values of P.
m = struct('V', 0, 'I', 0, 'P', 0, 'Isc', 0, 'Voc', 0, 'FF', NaN);
m.Voc = openCircuitVoltage(p);
if m.Voc == 0
    return                               % dark cell: no power
end
m.Isc = cellCurrent(p, 0);
power = @(V) V * cellCurrent(p, V);
g = (sqrt(5) - 1)/2;
lo = 0;
hi = m.Voc;
x1 = hi - g*(hi - lo);  x2 = lo + g*(hi - lo);
p1 = power(x1);         p2 = power(x2);
while hi - lo > 1e-9
    if p1 < p2
        lo = x1;  x1 = x2;  p1 = p2;
        x2 = lo + g*(hi - lo);  p2 = power(x2);
    else
        hi = x2;  x2 = x1;  p2 = p1;
        x1 = hi - g*(hi - lo);  p1 = power(x1);
    end
end
m.V = (lo + hi)/2;
m.I = cellCurrent(p, m.V);
m.P = m.V * m.I;
m.FF = m.P / (m.Voc * m.Isc);
end
