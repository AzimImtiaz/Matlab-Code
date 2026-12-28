function [X, f, t] = stft(x, fs, L, hop)
%STFT  Short-time Fourier transform with a periodic Hann window of L samples.
%   One column per frame, frequencies 0..fs/2. The signal is extended by L
%   zeros on both sides, so ISTFT returns every sample exactly.
arguments
    x (1,:) double
    fs (1,1) double {mustBePositive}
    L (1,1) double {mustBeInteger, mustBePositive} = 256
    hop (1,1) double {mustBeInteger, mustBePositive} = L/4
end
if mod(L, 2) || mod(L, hop) || hop > L/2, error('stft:hop', 'L must be even and a multiple (at least 2) of HOP.'); end
n = ceil((numel(x) + L)/hop) + 1;
v = [zeros(1, L), x, zeros(1, n*hop + L)];
i = (1:L).' + hop*(0:n-1);
X = fft(v(i).*hannPeriodic(L));  X = X(1:L/2+1, :);
f = (0:L/2).'*fs/L;  t = (hop*(0:n-1) - L/2)/fs;  % centre of each frame
end

function w = hannPeriodic(L), w = 0.5 - 0.5*cos(2*pi*(0:L-1).'/L); end
