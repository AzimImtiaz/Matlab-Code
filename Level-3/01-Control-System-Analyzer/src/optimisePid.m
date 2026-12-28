function [c, history] = optimisePid(p, starts, limits)
%OPTIMISEPID  Minimise ITAE of step plus load response under robustness limits.
%   Variables are log(Kp, Ki, Kd), so gains stay positive. The Nelder-Mead
%   search starts from each controller in STARTS. LIMITS holds
%     Ms        largest allowed sensitivity peak
%     overshoot largest allowed step overshoot [%]
%     noiseGain largest allowed controller gain at high frequency [V/rad]
%   Violations are punished in the cost, because the search is unconstrained.
s = servoScenario('nominal');  s.dt = 4e-4;
G = plantModel('position', p);
scale = servoPerformance(p, starts(1), s).itae;
options = optimset('Display', 'off', 'MaxFunEvals', 220, 'TolX', 1e-3, 'TolFun', 1e-4);
history = zeros(numel(starts), 2);
best = Inf;
for k = 1:numel(starts)
    x0 = log(max([starts(k).Kp starts(k).Ki starts(k).Kd], 1e-2));
    history(k, 1) = cost(x0);
    [x, history(k, 2)] = fminsearch(@cost, x0, options);
    if history(k, 2) < best, best = history(k, 2);  c = pidGains(exp(x)); end
end
c.name = 'Optimised';

    function J = cost(x)
        d = pidGains(exp(min(x, 12)));
        L = connectTf('series', pidTransfer(d), G);
        if routhTable(closedLoopPolynomial(L, 1)) > 0, J = 1e3;  return, end
        Ms = max(abs(1./(1 + evalTf(L, 1i*logspace(0, 4, 800)))));
        noise = d.Kp + d.Kd/d.Tf;
        q = servoPerformance(p, d, s);
        J = q.itae/scale + 100*max(0, q.overshoot - limits.overshoot)/100 ...
            + 100*max(0, Ms/limits.Ms - 1) + 100*max(0, noise/limits.noiseGain - 1);
    end
end
