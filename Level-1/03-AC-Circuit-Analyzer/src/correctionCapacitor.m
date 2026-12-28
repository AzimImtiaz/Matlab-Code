function [C, Qc] = correctionCapacitor(P, pfOld, pfNew, V, f)
%CORRECTIONCAPACITOR Shunt capacitor that raises a lagging power factor.
%   Real power P is unchanged, so Qc = P*(tan(acos(pfOld)) - tan(acos(pfNew)))
%   and C = Qc/(2*pi*f*V^2), with V the RMS supply voltage.
arguments
    P (1,1) double {mustBePositive, mustBeFinite}
    pfOld (1,1) double {mustBePositive, mustBeLessThanOrEqual(pfOld, 1)}
    pfNew (1,1) double {mustBePositive, mustBeLessThanOrEqual(pfNew, 1)}
    V (1,1) double {mustBePositive, mustBeFinite}
    f (1,1) double {mustBePositive, mustBeFinite}
end
if pfNew < pfOld
    error('AcAnalyzer:badTarget', 'The target power factor must not be lower than the present one.');
end
Qc = P * (tan(acos(pfOld)) - tan(acos(pfNew)));
C = Qc / (2*pi*f*V^2);
end
