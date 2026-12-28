function m = stepMetrics(t, y, final)
%STEPMETRICS  Rise time (10-90 %), settling time (2 %), overshoot [%], peak time.
arguments
    t (1,:) double
    y (1,:) double
    final (1,1) double {mustBeNonzero}
end
z = y/final;
m.rise = crossing(t, z, 0.9) - crossing(t, z, 0.1);
[top, k] = max(z);
m.overshoot = 100*max(0, top - 1);
m.peakTime = t(k);
last = find(abs(z - 1) > 0.02, 1, 'last');
if isempty(last),            m.settling = 0;
elseif last == numel(t),     m.settling = NaN;              % not settled in this window
else, m.settling = t(last) + (t(last+1) - t(last))*(abs(z(last) - 1) - 0.02) ...
        /(abs(z(last) - 1) - abs(z(last+1) - 1));
end
end

function x = crossing(t, z, level)
k = find(z >= level, 1);
if isempty(k), x = NaN;
elseif k == 1, x = t(1);
else, x = t(k-1) + (level - z(k-1))/(z(k) - z(k-1))*(t(k) - t(k-1)); end
end
