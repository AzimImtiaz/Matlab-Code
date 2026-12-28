function [X, count] = fftRadix4(x)
%FFTRADIX4  Iterative decimation-in-time FFT for lengths 4^m.
%   One radix-4 butterfly replaces four radix-2 butterflies. The factors -j and
%   -1 only exchange or negate parts, so they are no multiplications.
arguments
    x (1,:) double {mustBeNonempty}
end
N = numel(x);  m = round(log(N)/log(4));
if 4^m ~= N, error('fftRadix4:length', 'The length must be a power of four.'); end
X = x(digitReverse(N, 4) + 1);
count = struct('multiplications', 0, 'additions', 0);
for s = 1:m
    h = 4^(s-1);  k = (0:h-1).';
    X = reshape(X, 4*h, []);
    a = X(1:h, :);
    b = exp(-2i*pi*k/(4*h)).*X(h+1:2*h, :);
    c = exp(-2i*pi*2*k/(4*h)).*X(2*h+1:3*h, :);
    d = exp(-2i*pi*3*k/(4*h)).*X(3*h+1:4*h, :);
    p = a + c;  q = a - c;  r = b + d;  u = -1i*(b - d);
    X = [p + r; q + u; p - r; q - u];
    count.multiplications = count.multiplications + 3*(h - 1)*N/(4*h);
    count.additions = count.additions + 2*N;
end
X = reshape(X, 1, N);
end
