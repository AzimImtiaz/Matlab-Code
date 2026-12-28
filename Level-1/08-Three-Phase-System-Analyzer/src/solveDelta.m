function s = solveDelta(Vph, Z)
%SOLVEDELTA Delta-connected load [Zab Zbc Zca].
%   Each impedance sees a full line voltage. KCL at the corners gives the
%   line currents: Ia = Iab - Ica, Ib = Ibc - Iab, Ic = Ica - Ibc.
%   Fields: phaseVoltage, phaseCurrent, lineCurrent, S.
arguments
    Vph (3,1) double {mustBeFinite}
    Z (3,1) double {mustBeFinite, mustBeNonzero}
end
s.phaseVoltage = lineVoltages(Vph);
s.phaseCurrent = s.phaseVoltage ./ Z;
s.lineCurrent = s.phaseCurrent - s.phaseCurrent([3 1 2]);
s.S = sum(s.phaseVoltage .* conj(s.phaseCurrent));
end
