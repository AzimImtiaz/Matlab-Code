function [a0, a, b] = fourierCoefficients(f, T, N, M)
%FOURIERCOEFFICIENTS Fourier coefficients by numerical integration.
%   f(t) = a0 + sum_n [a(n)*cos(n*w0*t) + b(n)*sin(n*w0*t)],  w0 = 2*pi/T
%       a0   = (1/T) * integral of f over one period (the mean value)
%       a(n) = (2/T) * integral of f*cos(n*w0*t)
%       b(n) = (2/T) * integral of f*sin(n*w0*t)
%   The integrals use the midpoint rule with M strips. Midpoints never land
%   on a jump at t = 0 or t = T/2, so discontinuous waves are safe.
arguments
    f (1,1) function_handle
    T (1,1) double {mustBePositive, mustBeFinite}
    N (1,1) double {mustBeInteger, mustBePositive}
    M (1,1) double {mustBeInteger, mustBePositive} = 20000
end
if M < 20*N
    error('Fourier:tooFewSamples', 'Use at least 20 strips per harmonic (M >= 20*N).');
end
dt = T / M;
t = ((0:M-1) + 0.5) * dt;
y = f(t);
w0 = 2*pi / T;
a0 = sum(y) * dt / T;
a = zeros(1, N);
b = zeros(1, N);
for n = 1:N
    a(n) = 2/T * sum(y .* cos(n*w0*t)) * dt;
    b(n) = 2/T * sum(y .* sin(n*w0*t)) * dt;
end
end
