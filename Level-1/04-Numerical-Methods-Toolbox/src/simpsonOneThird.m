function I = simpsonOneThird(f, a, b, n)
%SIMPSONONETHIRD Integrate f from a to b with parabolas over strip pairs.
%   I = h/3*[f0 + 4*(odd points) + 2*(even points) + fn]. N must be even.
%   Global error is O(h^4) and cubics are integrated exactly.
arguments
    f (1,1) function_handle
    a (1,1) double {mustBeFinite}
    b (1,1) double {mustBeFinite}
    n (1,1) double {mustBeInteger, mustBePositive}
end
if mod(n, 2) ~= 0
    error('NumericalMethods:oddIntervals', 'Simpson''s 1/3 rule needs an even number of intervals.');
end
h = (b - a) / n;
y = f(a + (0:n)*h);
I = h/3 * (y(1) + 4*sum(y(2:2:end-1)) + 2*sum(y(3:2:end-2)) + y(end));
end
