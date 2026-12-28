function m = fitMetrics(y, yFit)
%FITMETRICS RMSE, mean absolute error, largest error and R-squared.
%   R2 = 1 - SSE/SST. It is NaN when every y value is the same.
arguments
    y (:,1) double {mustBeNonempty, mustBeFinite}
    yFit (:,1) double {mustBeFinite}
end
if numel(y) ~= numel(yFit)
    error('DataAnalysis:sizeMismatch', 'y and yFit must have the same length.');
end
e = y - yFit;
sst = sum((y - mean(y)).^2);
m.rmse = sqrt(mean(e.^2));
m.mae = mean(abs(e));
m.maxError = max(abs(e));
m.R2 = NaN;
if sst > 0
    m.R2 = 1 - sum(e.^2)/sst;
end
end
