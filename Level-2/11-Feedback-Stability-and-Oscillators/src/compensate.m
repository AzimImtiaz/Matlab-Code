function [L, x] = compensate(a, method, pm)
%COMPENSATE  Make the amplifier stable at unity gain with phase margin pm [deg].
%   'added'   an extra low-frequency pole x [Hz]
%   'moved'   the first pole is lowered to x [Hz]
%   'miller'  a capacitor x [F] around the second stage
switch method
    case 'added',  make = @(x) struct('T0', a.A0, 'fp', [x a.fp], 'fz', zeros(1, 0));
    case 'moved',  make = @(x) struct('T0', a.A0, 'fp', [x a.fp(2:3)], 'fz', zeros(1, 0));
    case 'miller', make = @(x) millerLoop(a, x);
    otherwise, error('compensate:method', 'Unknown method "%s".', method);
end
range = [-2 4];
if strcmp(method, 'miller'), range = [-13 -8]; end
x = 10^fzero(@(q) stabilityMargins(make(10^q)).pm - pm, range);
L = make(x);
end

function L = millerLoop(a, Cf)
[fp, fz] = millerPoles(a, Cf);
L = struct('T0', a.A0, 'fp', [fp a.f3], 'fz', fz);
end
