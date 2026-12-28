function s = solveStar(Vph, Z, Zn)
%SOLVESTAR Star-connected load [Za Zb Zc] with neutral-wire impedance ZN.
%   ZN = 0 is a perfect neutral (four-wire); ZN = Inf means no neutral wire.
%   KCL at the load star point gives the neutral displacement voltage:
%       Vn = (Va/Za + Vb/Zb + Vc/Zc) / (1/Za + 1/Zb + 1/Zc + 1/Zn)
%   Fields: Vn, phaseVoltage, phaseCurrent, lineCurrent, neutralCurrent, S.
arguments
    Vph (3,1) double {mustBeFinite}
    Z (3,1) double {mustBeFinite, mustBeNonzero}
    Zn (1,1) double = Inf
end
Y = 1 ./ Z;
if Zn == 0
    s.Vn = 0;
else
    s.Vn = sum(Vph .* Y) / (sum(Y) + 1/Zn);
end
s.phaseVoltage = Vph - s.Vn;
s.phaseCurrent = s.phaseVoltage .* Y;
s.lineCurrent = s.phaseCurrent;               % same wire in a star
s.neutralCurrent = sum(s.phaseCurrent);
s.S = sum(s.phaseVoltage .* conj(s.phaseCurrent));
end
