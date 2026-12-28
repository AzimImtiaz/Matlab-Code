function p = closedLoopPoles(L)
%CLOSEDLOOPPOLES  Roots of 1 + T(s) = 0 in rad/s.
%   Frequencies are divided by a middle value first, for good accuracy.
f0 = exp(mean(log(L.fp)));
num = L.T0;  den = 1;
for z = L.fz, num = conv(num, [f0/z 1]); end
for q = L.fp, den = conv(den, [f0/q 1]); end
num = [zeros(1, numel(den) - numel(num)) num];
p = 2*pi*f0*roots(den + num);
end
