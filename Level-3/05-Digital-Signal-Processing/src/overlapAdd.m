function [y, multiplications] = overlapAdd(x, h, N)
%OVERLAPADD  Filter a long signal in blocks with N-point FFTs.
%   Every block of N - M + 1 samples gives N output samples; the last M - 1
%   overlap with the next block and are added. MULTIPLICATIONS counts the real
%   multiplications of the FFTs and of the products.
arguments
    x (1,:) double
    h (1,:) double
    N (1,1) double {mustBeInteger, mustBePositive}
end
M = numel(h);  L = N - M + 1;
if L < 1, error('overlapAdd:length', 'The FFT must be at least as long as the filter.'); end
[H, c] = fftRadix2([h zeros(1, N - M)]);
y = zeros(1, numel(x) + N);  multiplications = 4*c.multiplications;
for s = 0:L:numel(x)-1
    block = x(s+1:min(s+L, end));
    [X, c1] = fftRadix2([block zeros(1, N - numel(block))]);
    [v, c2] = fftRadix2(conj(X.*H));             % inverse transform through the conjugate
    y(s + (1:N)) = y(s + (1:N)) + real(v)/N;
    multiplications = multiplications + 4*(c1.multiplications + c2.multiplications + N);
end
y = y(1:numel(x) + M - 1);
end
