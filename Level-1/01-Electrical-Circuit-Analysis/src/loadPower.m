function [P, efficiency] = loadPower(Vth, Rth, RL)
%LOADPOWER Power in a load fed by a Thevenin source, and its efficiency.
%   P = Vth^2*RL/(Rth+RL)^2 and efficiency = RL/(Rth+RL).
arguments
    Vth (1,1) double {mustBeFinite}
    Rth (1,1) double {mustBeFinite, mustBePositive}
    RL double {mustBeNonnegative, mustBeFinite}
end
P = Vth^2 * RL ./ (Rth + RL).^2;
efficiency = RL ./ (Rth + RL);
end
