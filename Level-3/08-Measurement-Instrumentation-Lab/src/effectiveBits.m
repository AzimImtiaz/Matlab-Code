function [enob, sinad] = effectiveBits(x)
%EFFECTIVEBITS  ENOB from a sine record with a whole number of periods.
%   A least-squares sine fit at the strongest bin is removed; the rest is
%   noise and distortion.
n = numel(x);  X = fft(x - mean(x));  [~, k] = max(abs(X(1:floor(n/2))));
a = 2*pi*(k - 1)*(0:n-1)/n;  M = [sin(a); cos(a); ones(1, n)].';
c = M\x(:);  r = x(:) - M*c;
sinad = 10*log10((c(1)^2 + c(2)^2)/2/mean(r.^2));  enob = (sinad - 1.7609)/6.0206;
end
