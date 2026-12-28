function r = checkLTI(system, t)
%CHECKLTI  Test a black-box system y = system(x, t) with two test signals.
%   Passing proves nothing for all inputs, but failing disproves the property.
dt = t(2) - t(1);
x1 = exp(-((t - 0.25*t(end))/(0.04*t(end))).^2);
x2 = (t > 0.15*t(end) & t < 0.3*t(end)) - 0.4*x1;
y = system(2*x1 - 3*x2, t);
r.linear = isClose(y, 2*system(x1, t) - 3*system(x2, t));
% A periodic system passes if the delay is a whole number of its periods, so
% two unrelated delays are used.
r.timeInvariant = true;
for part = [0.1371 0.2236]
    n = round(part*t(end)/dt);
    delay = @(x) [zeros(1, n), x(1:end-n)];
    r.timeInvariant = r.timeInvariant && ...
        isClose(system(delay(x1), t), delay(system(x1, t)));
end
end

function ok = isClose(a, b)
ok = max(abs(a - b)) < 1e-6*max([max(abs(a)), max(abs(b)), 1]);
end
