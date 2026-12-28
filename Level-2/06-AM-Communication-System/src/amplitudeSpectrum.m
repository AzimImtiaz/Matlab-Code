function [f, A] = amplitudeSpectrum(x, fs)
%AMPLITUDESPECTRUM  Single-sided amplitudes of a signal with whole cycles.
N = numel(x);
A = abs(fft(x))/N;
A = A(1:floor(N/2)+1);
A(2:end-1) = 2*A(2:end-1);
f = (0:floor(N/2))*fs/N;
end
