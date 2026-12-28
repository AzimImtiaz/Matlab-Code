function [P, W1, W2] = twoWattmeter(Vph, Iline)
%TWOWATTMETER Total power of a three-wire load from two wattmeters.
%   W1 = Re(Vab*conj(Ia)), W2 = Re(Vcb*conj(Ic)), P = W1 + W2.
%   Only valid without a neutral wire, because it needs Ia + Ib + Ic = 0.
arguments
    Vph (3,1) double {mustBeFinite}
    Iline (3,1) double {mustBeFinite}
end
if abs(sum(Iline)) > 1e-9 * max(abs(Iline))
    error('ThreePhase:neutralCurrent', 'The two-wattmeter method needs Ia + Ib + Ic = 0.');
end
W1 = real((Vph(1) - Vph(2)) * conj(Iline(1)));
W2 = real((Vph(3) - Vph(2)) * conj(Iline(3)));
P = W1 + W2;
end
