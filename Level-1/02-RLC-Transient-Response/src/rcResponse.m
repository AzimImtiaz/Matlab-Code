function [vC, i] = rcResponse(R, C, Vs, V0, t)
%RCRESPONSE Series RC circuit after switching to a source Vs at t = 0.
%   From KVL:  R*C*dvC/dt + vC = Vs,  with vC(0) = V0.
%   Charging: V0 = 0. Discharging: Vs = 0.
arguments
    R (1,1) double {mustBePositive, mustBeFinite}
    C (1,1) double {mustBePositive, mustBeFinite}
    Vs (1,1) double {mustBeFinite}
    V0 (1,1) double {mustBeFinite}
    t double {mustBeNonnegative}
end
tau = R * C;
vC = Vs + (V0 - Vs) * exp(-t / tau);
i = (Vs - vC) / R;
end
