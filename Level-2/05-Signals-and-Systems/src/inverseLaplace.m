function x = inverseLaplace(num, den, t)
%INVERSELAPLACE  x(t) for t >= 0 from a strictly proper N(s)/D(s).
%   Partial fractions with distinct poles: x(t) = sum r_k*exp(p_k*t),
%   r_k = N(p_k)/D'(p_k).
num = num(find(num, 1):end);
if numel(num) >= numel(den)
    error('inverseLaplace:improper', 'The numerator degree must be lower.');
end
p = roots(den);
gap = abs(p - p.') + diag(inf(numel(p), 1));
if any(gap(:) < 1e-6*max(1, max(abs(p))))
    error('inverseLaplace:repeatedPoles', 'Repeated poles are not supported.');
end
r = polyval(num, p)./polyval(polyder(den), p);
x = reshape(real(exp(t(:)*p.')*r), size(t));
end
