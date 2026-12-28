function Req = parallelResistance(R)
%PARALLELRESISTANCE Equivalent of parallel resistors: 1/Req = 1/R1 + 1/R2 + ...
%   A 0-ohm branch (short circuit) correctly gives Req = 0.
arguments
    R (1,:) double {mustBeNonempty, mustBeFinite, mustBeNonnegative}
end
Req = 1 / sum(1 ./ R);
end
