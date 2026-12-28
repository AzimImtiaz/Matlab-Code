function c = calibrate(x, y, order)
%CALIBRATE  Least-squares calibration y = p(x) with uncertainty.
%   X is the instrument reading, Y the reference. c.apply(x) corrects a
%   reading, c.u(x) is the standard uncertainty of the curve at x, c.s the
%   residual standard deviation.
arguments
    x (:,1) double
    y (:,1) double
    order (1,1) double {mustBeInteger, mustBePositive} = 1
end
if numel(x) ~= numel(y) || numel(x) < order + 2, error('calibrate:points', 'At least ORDER + 2 pairs are required.'); end
m = mean(x);  w = max(abs(x - m));  M = ((x - m)/w).^(0:order);               % scaled for accuracy
c.p = M\y;  c.s = norm(y - M*c.p)/sqrt(numel(x) - order - 1);
C = c.s^2*inv(M.'*M);  row = @(z) ((z(:) - m)/w).^(0:order);
c.apply = @(z) reshape(row(z)*c.p, size(z));  c.u = @(z) reshape(sqrt(sum((row(z)*C).*row(z), 2)), size(z));
c.freedom = numel(x) - order - 1;
end
