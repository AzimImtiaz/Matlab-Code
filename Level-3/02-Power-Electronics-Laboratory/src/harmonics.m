function c = harmonics(x, order)
%HARMONICS  Complex peak amplitudes of harmonics 1..order of one full period.
%   The samples are taken in the middle of their intervals. The factor
%   exp(-j pi k/n) corrects the FFT for this half-sample shift.
n = numel(x);
k = (1:order).';
X = fft(x(:));
c = 2/n*X(k + 1).*exp(-1i*pi*k/n);
end
