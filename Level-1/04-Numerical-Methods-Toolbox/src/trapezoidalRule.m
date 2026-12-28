function I = trapezoidalRule(f, a, b, n)
%TRAPEZOIDALRULE Integrate f from a to b with n straight-line strips.
%   I = h*[f0/2 + f1 + ... + f(n-1) + fn/2]. Global error is O(h^2).
arguments
    f (1,1) function_handle
    a (1,1) double {mustBeFinite}
    b (1,1) double {mustBeFinite}
    n (1,1) double {mustBeInteger, mustBePositive}
end
h = (b - a) / n;
y = f(a + (0:n)*h);
I = h * (y(1)/2 + sum(y(2:end-1)) + y(end)/2);
end
