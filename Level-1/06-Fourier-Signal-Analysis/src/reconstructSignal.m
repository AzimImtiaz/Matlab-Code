function x = reconstructSignal(a0, a, b, T, t)
%RECONSTRUCTSIGNAL Partial Fourier sum using every harmonic supplied.
if numel(a) ~= numel(b)
    error('Fourier:sizeMismatch', 'a and b must have the same length.');
end
w0 = 2*pi / T;
x = a0 * ones(size(t));
for n = 1:numel(a)
    x = x + a(n)*cos(n*w0*t) + b(n)*sin(n*w0*t);
end
end
