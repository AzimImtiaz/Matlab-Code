function yq = lagrangeInterpolation(x, y, xq)
%LAGRANGEINTERPOLATION Polynomial through every point (x,y), evaluated at xq.
%   p(xq) = sum_k y_k * prod_{j~=k} (xq - x_j)/(x_k - x_j)
arguments
    x (1,:) double {mustBeNonempty, mustBeFinite}
    y (1,:) double {mustBeFinite}
    xq double {mustBeFinite}
end
if numel(x) ~= numel(y)
    error('NumericalMethods:sizeMismatch', 'x and y must have the same length.');
end
if numel(unique(x)) ~= numel(x)
    error('NumericalMethods:repeatedPoint', 'The x values must all be different.');
end
yq = zeros(size(xq));
for k = 1:numel(x)
    basis = ones(size(xq));
    for j = [1:k-1, k+1:numel(x)]
        basis = basis .* (xq - x(j)) / (x(k) - x(j));
    end
    yq = yq + y(k) * basis;
end
end
