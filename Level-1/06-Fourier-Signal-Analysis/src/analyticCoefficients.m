function [a0, a, b] = analyticCoefficients(type, N, A)
%ANALYTICCOEFFICIENTS Hand-derived Fourier coefficients of PERIODICWAVE signals.
arguments
    type (1,:) char
    N (1,1) double {mustBeInteger, mustBePositive}
    A (1,1) double {mustBeFinite}
end
n = 1:N;
isOdd = mod(n, 2) == 1;
a0 = 0;
a = zeros(1, N);
b = zeros(1, N);
switch type
    case 'square'
        b(isOdd) = 4*A ./ (pi*n(isOdd));
    case 'sawtooth'
        b = 2*A * (-1).^(n+1) ./ (pi*n);
    case 'triangle'
        a(isOdd) = 8*A ./ (pi^2*n(isOdd).^2);
    case 'halfwave'
        a0 = A/pi;
        b(1) = A/2;
        a(~isOdd) = -2*A ./ (pi*(n(~isOdd).^2 - 1));
    case 'fullwave'
        a0 = 2*A/pi;
        a(~isOdd) = -4*A ./ (pi*(n(~isOdd).^2 - 1));
    otherwise
        error('Fourier:unknownWave', 'Unknown waveform "%s".', type);
end
end
