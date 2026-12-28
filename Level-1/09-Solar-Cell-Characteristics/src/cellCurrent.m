function I = cellCurrent(p, V)
%CELLCURRENT Terminal current of the single-diode model at voltage V.
%   I appears on both sides of the model equation
%       I = Iph - I0*(exp((V + I*Rs)/a) - 1) - (V + I*Rs)/Rsh
%   so it is found with Newton-Raphson. The residual falls steadily as I
%   rises, so there is exactly one solution.
arguments
    p (1,1) struct
    V double {mustBeFinite}
end
I = zeros(size(V));
for k = 1:numel(V)
    % Starting where the diode voltage is at most Voc avoids overflow.
    x = min(p.Iph, (p.a*log(p.Iph/p.I0 + 1) - V(k)) / max(p.Rs, eps));
    converged = false;
    for iter = 1:100
        Vd = V(k) + x*p.Rs;
        e = p.I0 * exp(Vd/p.a);
        residual = p.Iph - (e - p.I0) - Vd/p.Rsh - x;
        slope = -e*p.Rs/p.a - p.Rs/p.Rsh - 1;
        step = residual / slope;
        x = x - step;
        if abs(step) < 1e-12 * max(1, p.Iph)
            converged = true;
            break
        end
    end
    if ~converged
        error('SolarCell:noConvergence', 'No solution found at V = %g V.', V(k));
    end
    I(k) = x;
end
end
