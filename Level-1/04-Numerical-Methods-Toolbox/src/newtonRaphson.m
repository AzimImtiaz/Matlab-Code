function [root, history] = newtonRaphson(f, df, x0, tol, maxIter)
%NEWTONRAPHSON Find a root from x(k+1) = x(k) - f(x(k))/f'(x(k)).
%   DF is the analytical derivative of F.
arguments
    f (1,1) function_handle
    df (1,1) function_handle
    x0 (1,1) double {mustBeFinite}
    tol (1,1) double {mustBePositive} = 1e-10
    maxIter (1,1) double {mustBeInteger, mustBePositive} = 100
end
rows = zeros(maxIter, 4);
root = x0;
for k = 1:maxIter
    slope = df(root);
    if slope == 0 || ~isfinite(slope)
        error('NumericalMethods:zeroSlope', 'The derivative is zero or not finite at x = %g.', root);
    end
    step = f(root) / slope;
    root = root - step;
    rows(k,:) = [k, root, f(root), abs(step)];
    if abs(step) < tol
        history = array2table(rows(1:k,:), 'VariableNames', ...
            {'Iteration', 'Estimate', 'FunctionValue', 'ApproxError'});
        return
    end
end
error('NumericalMethods:noConvergence', 'Newton-Raphson did not converge in %d iterations.', maxIter);
end
