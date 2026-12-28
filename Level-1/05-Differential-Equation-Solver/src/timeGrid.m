function [t, h] = timeGrid(tspan, h)
%TIMEGRID Equal steps from tspan(1) to tspan(2). H must divide the interval.
arguments
    tspan (1,2) double {mustBeFinite}
    h (1,1) double {mustBePositive, mustBeFinite}
end
if tspan(2) <= tspan(1)
    error('OdeSolver:badInterval', 'The end time must be after the start time.');
end
n = round(diff(tspan) / h);
if n < 1 || abs(n*h - diff(tspan)) > 1e-9 * diff(tspan)
    error('OdeSolver:badStep', 'The step must divide the time interval exactly.');
end
t = linspace(tspan(1), tspan(2), n + 1).';
h = diff(tspan) / n;
end
