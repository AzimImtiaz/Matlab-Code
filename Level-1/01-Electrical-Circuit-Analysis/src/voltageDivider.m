function V = voltageDivider(Vs, R)
%VOLTAGEDIVIDER Voltage across each series resistor: Vk = Vs*Rk/sum(R).
arguments
    Vs (1,1) double {mustBeFinite}
    R (1,:) double {mustBeNonempty, mustBeFinite, mustBePositive}
end
V = Vs * R / seriesResistance(R);
end
