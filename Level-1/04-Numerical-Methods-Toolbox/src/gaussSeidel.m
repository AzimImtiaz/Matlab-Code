function [x, history] = gaussSeidel(A, b, x0, tol, maxIter)
%GAUSSSEIDEL Solve A*x = b iteratively, using each new value immediately.
%   HISTORY has one row per iteration: [iteration, x', max |change|].
%   Convergence is guaranteed when A is strictly diagonally dominant. For any
%   other matrix a warning is given and the method may fail.
[A, b] = checkSystem(A, b);
n = numel(b);
if nargin < 3 || isempty(x0), x0 = zeros(n, 1); end
if nargin < 4, tol = 1e-10; end
if nargin < 5, maxIter = 500; end
if any(diag(A) == 0)
    error('NumericalMethods:zeroDiagonal', 'Gauss-Seidel needs non-zero diagonal entries.');
end
if any(2*abs(diag(A)) <= sum(abs(A), 2))
    warning('NumericalMethods:notDominant', ...
        'A is not strictly diagonally dominant, so convergence is not guaranteed.');
end
x = x0(:);
history = zeros(maxIter, n + 2);
for k = 1:maxIter
    old = x;
    for i = 1:n
        others = [1:i-1, i+1:n];
        x(i) = (b(i) - A(i,others) * x(others,1)) / A(i,i);
    end
    change = max(abs(x - old));
    history(k,:) = [k, x.', change];
    if ~isfinite(change)
        break
    end
    if change < tol
        history = history(1:k,:);
        return
    end
end
error('NumericalMethods:noConvergence', 'Gauss-Seidel did not converge.');
end
