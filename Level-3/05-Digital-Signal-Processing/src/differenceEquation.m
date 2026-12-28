function y = differenceEquation(b, a, x)
%DIFFERENCEEQUATION  Response of a digital filter from rest, sample by sample.
%   a0 y[n] = sum b_k x[n-k] - sum a_k y[n-k]. Direct form II transposed.
arguments
    b (1,:) double
    a (1,:) double
    x (1,:) double
end
if a(1) == 0, error('differenceEquation:leading', 'a(1) must not be zero.'); end
n = max(numel(a), numel(b));
b = [b zeros(1, n - numel(b))]/a(1);  a = [a zeros(1, n - numel(a))]/a(1);
z = zeros(1, n);                                 % z(n) stays zero
y = zeros(size(x));
for k = 1:numel(x)
    y(k) = b(1)*x(k) + z(1);
    z(1:n-1) = b(2:n)*x(k) - a(2:n)*y(k) + z(2:n);
end
end
