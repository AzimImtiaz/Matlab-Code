function Z = seriesImpedance(R, L, C, f)
%SERIESIMPEDANCE Z = R + jwL + 1/(jwC) for a series circuit.
%   Leave out a component with R = 0, L = 0 or C = Inf.
arguments
    R (1,1) double {mustBeNonnegative}
    L (1,1) double {mustBeNonnegative}
    C (1,1) double {mustBePositive}
    f double {mustBePositive}
end
w = 2*pi*f;
Z = R + 1j*(w*L - 1./(w*C));
end
