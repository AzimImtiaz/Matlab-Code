function x = luSolve(L, U, P, b)
%LUSOLVE Solve A*x = b using P*A = L*U.
%   Forward substitution solves L*y = P*b, then back-substitution U*x = y.
%   The factors can be reused for any number of right-hand sides.
n = size(L, 1);
if numel(b) ~= n
    error('NumericalMethods:sizeMismatch', 'b must have %d values.', n);
end
d = P * b(:);
y = zeros(n, 1);
for i = 1:n
    y(i) = d(i) - L(i,1:i-1) * y(1:i-1,1);
end
x = zeros(n, 1);
for i = n:-1:1
    x(i) = (y(i) - U(i,i+1:n) * x(i+1:n,1)) / U(i,i);
end
end
