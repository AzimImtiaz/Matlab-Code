function I = currentDivider(Is, R)
%CURRENTDIVIDER Current in each parallel resistor: Ik = Is*Req/Rk.
arguments
    Is (1,1) double {mustBeFinite}
    R (1,:) double {mustBeNonempty, mustBeFinite, mustBePositive}
end
I = Is * parallelResistance(R) ./ R;
end
