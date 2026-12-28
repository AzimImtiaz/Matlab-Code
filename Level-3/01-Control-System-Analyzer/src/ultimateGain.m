function [Ku, wu] = ultimateGain(G)
%ULTIMATEGAIN  Proportional gain at which 1 + K G(s) = 0 reaches the imaginary axis.
%   Found by bisection on the Routh criterion. WU is the oscillation frequency.
unstable = @(K) routhTable(closedLoopPolynomial(G, K)) > 0;
lo = 1e-9;  hi = 1;
if unstable(lo), error('ultimateGain:unstable', 'The loop is unstable even at low gain.'); end
while ~unstable(hi)
    lo = hi;  hi = 10*hi;
    if hi > 1e12, Ku = Inf;  wu = NaN;  return, end
end
for k = 1:200
    mid = (lo + hi)/2;
    if unstable(mid), hi = mid; else, lo = mid; end
    if hi - lo < 1e-13*hi, break, end
end
Ku = (lo + hi)/2;
r = roots(closedLoopPolynomial(G, Ku));
[~, i] = min(abs(real(r)));
wu = abs(imag(r(i)));
end
