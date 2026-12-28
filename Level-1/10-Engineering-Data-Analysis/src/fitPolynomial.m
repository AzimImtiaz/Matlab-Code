function model = fitPolynomial(x, y, degree)
%FITPOLYNOMIAL Least-squares polynomial from the normal equations.
%   Minimising sum((y - X*c)^2) gives (X'*X)*c = X'*y, which is solved with
%   gaussElimination from Project 04. x is first shifted and scaled to
%   z = (x - centre)/scale, because powers of raw x values make X'*X badly
%   conditioned. MODEL has fields coefficients (lowest power first), centre,
%   scale and degree. Use evaluatePolynomial to evaluate it.
arguments
    x (:,1) double {mustBeNonempty, mustBeFinite}
    y (:,1) double {mustBeFinite}
    degree (1,1) double {mustBeInteger, mustBeNonnegative}
end
if numel(x) ~= numel(y)
    error('DataAnalysis:sizeMismatch', 'x and y must have the same length.');
end
if numel(unique(x)) < degree + 1
    error('DataAnalysis:tooFewPoints', 'Degree %d needs at least %d different x values.', degree, degree + 1);
end
centre = mean(x);
scale = max(abs(x - centre));
if scale == 0
    scale = 1;
end
X = ((x - centre)/scale) .^ (0:degree);
model = struct('coefficients', gaussElimination(X.'*X, X.'*y), ...
    'centre', centre, 'scale', scale, 'degree', degree);
end
