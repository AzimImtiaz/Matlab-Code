function r = digitReverse(N, base)
%DIGITREVERSE  Numbers 0..N-1 with their digits in BASE written backwards.
n = 0:N-1;  r = zeros(1, N);
for k = 1:round(log(N)/log(base))
    r = base*r + mod(n, base);
    n = floor(n/base);
end
end
