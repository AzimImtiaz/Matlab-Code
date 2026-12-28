function s = filterSections(type, n, spec)
%FILTERSECTIONS  Natural frequency [rad/s] and Q of each section, lowest Q first.
%   Q = 0.5 with flag first = true marks a first-order section.
%   Butterworth: the 3 dB frequency is placed midway between the two limits
%   that the passband and the stopband allow.
k = 1:ceil(n/2);
theta = pi*(2*k - 1)/(2*n);                     % angle from the imaginary axis
if strcmp(type, 'butterworth')
    lo = spec.fp/(10^(spec.Ap/10) - 1)^(1/(2*n));
    hi = spec.fs/(10^(spec.As/10) - 1)^(1/(2*n));
    p = 2*pi*sqrt(lo*hi)*(-sin(theta) + 1i*cos(theta));
else
    a = asinh(1/sqrt(10^(spec.Ap/10) - 1))/n;
    p = 2*pi*spec.fp*(-sinh(a)*sin(theta) + 1i*cosh(a)*cos(theta));
end
w0 = abs(p);
Q = w0./(-2*real(p));
first = mod(n, 2) == 1 & k == ceil(n/2);
[~, order] = sortrows([~first(:), Q(:)]);
s = struct('w0', num2cell(w0(order)), 'Q', num2cell(Q(order)), 'first', num2cell(first(order)));
end
