function R = isolationResistor(o, CL, pm)
%ISOLATIONRESISTOR  Resistor between output and load for phase margin pm [deg].
%   Zero if the margin is already large enough.
excess = @(r) stabilityMargins(followerLoop(o, CL, r)).pm - pm;
R = 0;
if excess(0) < 0, R = fzero(excess, [0, 20*o.Ro]); end
end
