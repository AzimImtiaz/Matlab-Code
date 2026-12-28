function [y, G] = suppressNoise(x, fs, noiseTime, rule)
%SUPPRESSNOISE  Spectral noise reduction with a noise-only lead-in.
%   The first NOISETIME seconds give the noise power per frequency. RULE:
%   'subtraction'  power subtraction, oversubtraction 2, floor -26 dB
%   'wiener'       gain xi/(1+xi) with the decision-directed estimate of the
%                  a priori SNR (Ephraim and Malah, 1984), weight 0.98
%   The phase of the noisy signal is kept.
arguments
    x (1,:) double
    fs (1,1) double {mustBePositive}
    noiseTime (1,1) double {mustBePositive}
    rule (1,:) char {mustBeMember(rule, {'subtraction', 'wiener'})}
end
L = 2*round(0.016*fs);  L = 4*round(L/4);  hop = L/4;             % 32 ms frames, 75 % overlap
[X, ~, t] = stft(x, fs, L, hop);
quiet = t > L/fs/2 & t < noiseTime - L/fs/2;
if nnz(quiet) < 4, error('suppressNoise:lead', 'The noise-only part is too short.'); end
N = mean(abs(X(:, quiet)).^2, 2);
gamma = abs(X).^2./N;                             % a posteriori SNR
if strcmp(rule, 'subtraction')
    G = sqrt(max(1 - 2./gamma, 0.05^2));
else
    G = zeros(size(X));  last = zeros(size(N));
    for k = 1:size(X, 2)
        xi = max(0.98*last + 0.02*max(gamma(:,k) - 1, 0), 10^-2.5);
        G(:,k) = xi./(1 + xi);
        last = G(:,k).^2.*gamma(:,k);
    end
end
y = istft(G.*X, L, hop, numel(x));
end
