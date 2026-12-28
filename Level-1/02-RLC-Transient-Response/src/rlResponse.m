function [iL, vL] = rlResponse(R, L, Vs, I0, t)
%RLRESPONSE Series RL circuit after switching to a source Vs at t = 0.
%   From KVL:  L*di/dt + R*i = Vs,  with i(0) = I0.
arguments
    R (1,1) double {mustBePositive, mustBeFinite}
    L (1,1) double {mustBePositive, mustBeFinite}
    Vs (1,1) double {mustBeFinite}
    I0 (1,1) double {mustBeFinite}
    t double {mustBeNonnegative}
end
tau = L / R;
iFinal = Vs / R;
iL = iFinal + (I0 - iFinal) * exp(-t / tau);
vL = Vs - R * iL;
end
