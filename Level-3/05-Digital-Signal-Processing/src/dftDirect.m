function [X, count] = dftDirect(x)
%DFTDIRECT  Discrete Fourier transform from the definition, N^2 products.
arguments
    x (1,:) double {mustBeNonempty}
end
N = numel(x);  n = 0:N-1;
W = exp(-2i*pi*n/N);                             % powers of the root, reused through mod
X = zeros(1, N);
for k = n, X(k+1) = sum(x.*W(mod(k*n, N) + 1)); end
count = struct('multiplications', N^2, 'additions', N*(N-1));
end
