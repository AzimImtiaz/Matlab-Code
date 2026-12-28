function T1 = stepLimit(T0, Tmax)
%STEPLIMIT  Largest load torque after a sudden step from T0, by equal areas.
%   No damping. The rotor just reaches the unstable angle and turns back.
d0 = asin(T0/Tmax);
excess = @(T) Tmax*(cos(d0) - cos(pi - asin(T/Tmax))) - T*(pi - asin(T/Tmax) - d0);
T1 = fzero(excess, [T0 + 1e-9*Tmax, Tmax*(1 - 1e-12)]);
end
