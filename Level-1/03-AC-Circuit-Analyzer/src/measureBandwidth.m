function [f1, f2, fPeak] = measureBandwidth(f, magnitude)
%MEASUREBANDWIDTH Read the half-power frequencies from a sampled peak.
%   Finds where MAGNITUDE crosses max/sqrt(2) on each side of its peak, using
%   linear interpolation between samples. It uses only the curve, so it can
%   check the bandwidth formula independently.
arguments
    f (1,:) double {mustBePositive}
    magnitude (1,:) double {mustBeNonnegative}
end
[peak, k] = max(magnitude);
fPeak = f(k);
level = peak / sqrt(2);
lo = find(magnitude(1:k) < level, 1, 'last');
hi = k - 1 + find(magnitude(k:end) < level, 1, 'first');
if isempty(lo) || isempty(hi)
    error('AcAnalyzer:rangeTooNarrow', 'The sweep does not include both half-power points.');
end
cross = @(a, b) f(a) + (level - magnitude(a)) * (f(b) - f(a)) / (magnitude(b) - magnitude(a));
f1 = cross(lo, lo + 1);
f2 = cross(hi - 1, hi);
end
