function [f, amplitude] = dftSpectrum(x, fs)
%DFTSPECTRUM Single-sided amplitude spectrum from the DFT definition.
%   X(k) = (1/N) * sum_m x(m)*exp(-j*2*pi*k*m/N)
%   Amplitudes are exact when the record holds a whole number of periods.
%   The direct sum needs N^2 operations; an FFT gives the same numbers faster.
arguments
    x (1,:) double {mustBeNonempty, mustBeFinite}
    fs (1,1) double {mustBePositive, mustBeFinite}
end
N = numel(x);
half = floor(N/2);
k = (0:half).';
m = 0:N-1;
X = exp(-2j*pi*k*m/N) * x.' / N;
amplitude = 2*abs(X).';
amplitude(1) = amplitude(1)/2;              % DC has no mirror image
if mod(N, 2) == 0
    amplitude(end) = amplitude(end)/2;      % neither has the fs/2 term
end
f = (0:half) * fs / N;
end
