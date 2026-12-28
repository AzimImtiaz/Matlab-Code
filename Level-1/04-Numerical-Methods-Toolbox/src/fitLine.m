function [slope, intercept, R2] = fitLine(x, y)
%FITLINE Least-squares straight line y = slope*x + intercept.
%   Setting the derivatives of sum((y - m*x - c)^2) to zero gives
%   m = Sxy/Sxx and c = mean(y) - m*mean(x).
arguments
    x (:,1) double {mustBeFinite}
    y (:,1) double {mustBeFinite}
end
if numel(x) ~= numel(y) || numel(x) < 2
    error('NumericalMethods:sizeMismatch', 'x and y need the same length, at least 2.');
end
dx = x - mean(x);
dy = y - mean(y);
if all(dx == 0)
    error('NumericalMethods:repeatedPoint', 'x needs at least two different values.');
end
slope = sum(dx .* dy) / sum(dx.^2);
intercept = mean(y) - slope * mean(x);
R2 = 1 - sum((y - slope*x - intercept).^2) / sum(dy.^2);
end
