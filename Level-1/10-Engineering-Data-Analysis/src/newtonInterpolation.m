function [yq, c] = newtonInterpolation(x, y, xq)
%NEWTONINTERPOLATION Interpolating polynomial from divided differences.
%   p(x) = c1 + c2*(x-x1) + c3*(x-x1)*(x-x2) + ...
%   C holds the divided differences (top row of the usual table). A new data
%   point adds one term without changing the earlier ones.
arguments
    x (1,:) double {mustBeNonempty, mustBeFinite}
    y (1,:) double {mustBeFinite}
    xq double {mustBeFinite}
end
n = numel(x);
if numel(y) ~= n
    error('DataAnalysis:sizeMismatch', 'x and y must have the same length.');
end
if numel(unique(x)) ~= n
    error('DataAnalysis:repeatedPoint', 'The x values must all be different.');
end
c = y;
for order = 1:n-1
    for i = n:-1:order+1
        c(i) = (c(i) - c(i-1)) / (x(i) - x(i-order));
    end
end
yq = c(n) * ones(size(xq));
for i = n-1:-1:1
    yq = yq .* (xq - x(i)) + c(i);
end
end
