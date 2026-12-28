function y = bandFilter(x, fs, fLow, fHigh)
%BANDFILTER  Ideal band-pass filter fLow..fHigh [Hz], applied with the FFT.
%   x must be periodic in its window (whole cycles) or be noise.
N = numel(x);
f = (0:N-1)*fs/N;
f = min(f, fs - f);                             % distance from 0 Hz
y = real(ifft(fft(x).*(f >= fLow & f <= fHigh)));
end
