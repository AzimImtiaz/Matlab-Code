function [X, count] = fftRadix2(x)
%FFTRADIX2  Iterative decimation-in-time FFT for lengths 2^m.
%   COUNT gives complex multiplications and additions. Products with W = 1 are
%   not counted because they are not needed.
arguments
    x (1,:) double {mustBeNonempty}
end
N = numel(x);  m = round(log2(N));
if 2^m ~= N, error('fftRadix2:length', 'The length must be a power of two.'); end
X = x(digitReverse(N, 2) + 1);
count = struct('multiplications', 0, 'additions', 0);
for s = 1:m
    h = 2^(s-1);                                 % half the size of the butterflies
    W = exp(-1i*pi*(0:h-1)/h).';
    X = reshape(X, 2*h, []);
    t = W.*X(h+1:end, :);
    X = [X(1:h, :) + t; X(1:h, :) - t];
    count.multiplications = count.multiplications + (h - 1)*N/(2*h);
    count.additions = count.additions + N;
end
X = reshape(X, 1, N);
end
