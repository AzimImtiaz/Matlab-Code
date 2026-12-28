function [root, history] = bisectionMethod(f, a, b, tol, maxIter)
%BISECTIONMETHOD Find a root of f in [a,b] by repeated halving.
%   HISTORY is a table with one row per iteration. ApproxError is |change in
%   the estimate|; iteration stops when half the bracket is below TOL.
arguments
    f (1,1) function_handle
    a (1,1) double {mustBeFinite}
    b (1,1) double {mustBeFinite}
    tol (1,1) double {mustBePositive} = 1e-10
    maxIter (1,1) double {mustBeInteger, mustBePositive} = 200
end
[fa, fb] = checkBracket(f, a, b);
rows = zeros(maxIter, 5);
root = NaN;
if fa == 0 || fb == 0            % an end point is already the root
    root = a*(fa == 0) + b*(fa ~= 0);
    history = iterationTable([a b root 0 0]);
    return
end
for k = 1:maxIter
    old = root;
    root = (a + b) / 2;
    fr = f(root);
    rows(k,:) = [a, b, root, fr, abs(root - old)];
    if fr == 0 || (b - a)/2 < tol
        history = iterationTable(rows(1:k,:));
        return
    end
    if sign(fr) == sign(fa)      % root is in the right half
        a = root;
        fa = fr;
    else
        b = root;
    end
end
error('NumericalMethods:noConvergence', 'Bisection did not converge in %d iterations.', maxIter);
end
