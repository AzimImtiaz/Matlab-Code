function Z = parallelImpedance(R, L, C, f)
%PARALLELIMPEDANCE Z = 1/(1/R + 1/(jwL) + jwC) for a parallel circuit.
%   Leave out a component with R = Inf, L = Inf or C = 0.
arguments
    R (1,1) double {mustBePositive}
    L (1,1) double {mustBePositive}
    C (1,1) double {mustBeNonnegative}
    f double {mustBePositive}
end
w = 2*pi*f;
Y = 1/R + 1j*(w*C - 1./(w*L));
Z = 1 ./ Y;
end
