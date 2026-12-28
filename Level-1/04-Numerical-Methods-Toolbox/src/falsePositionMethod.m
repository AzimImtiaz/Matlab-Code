function [root, history] = falsePositionMethod(f, a, b, tol, maxIter)
%FALSEPOSITIONMETHOD Find a root of f in [a,b] with a straight-line estimate.
%   The estimate is where the chord from (a,f(a)) to (b,f(b)) crosses zero.
%   Iteration stops when the estimate changes by less than TOL. On a strongly
%   curved function one end point stays fixed and convergence is slow.
arguments
    f (1,1) function_handle
    a (1,1) double {mustBeFinite}
    b (1,1) double {mustBeFinite}
    tol (1,1) double {mustBePositive} = 1e-10
    maxIter (1,1) double {mustBeInteger, mustBePositive} = 5000
end
[fa, fb] = checkBracket(f, a, b);
rows = zeros(maxIter, 5);
root = NaN;
for k = 1:maxIter
    old = root;
    root = (a*fb - b*fa) / (fb - fa);
    fr = f(root);
    rows(k,:) = [a, b, root, fr, abs(root - old)];
    if fr == 0 || abs(root - old) < tol
        history = iterationTable(rows(1:k,:));
        return
    end
    if sign(fr) == sign(fa)
        a = root;  fa = fr;
    else
        b = root;  fb = fr;
    end
end
error('NumericalMethods:noConvergence', 'False position did not converge in %d iterations.', maxIter);
end
