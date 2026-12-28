function Req = seriesResistance(R)
%SERIESRESISTANCE Equivalent of series resistors: Req = R1 + R2 + ...
arguments
    R (1,:) double {mustBeNonempty, mustBeFinite, mustBeNonnegative}
end
Req = sum(R);
end
