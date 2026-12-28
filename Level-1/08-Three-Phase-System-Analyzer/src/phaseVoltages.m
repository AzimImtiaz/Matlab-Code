function Vph = phaseVoltages(Vline, sequence)
%PHASEVOLTAGES RMS phase-to-neutral phasors of a balanced star source.
%   VLINE is the RMS line-to-line voltage; |Vph| = Vline/sqrt(3), Va is the
%   reference (0 degrees). SEQUENCE is 'abc' (default) or 'acb'.
arguments
    Vline (1,1) double {mustBePositive, mustBeFinite}
    sequence (1,:) char {mustBeMember(sequence, {'abc','acb'})} = 'abc'
end
shift = 2*pi/3;
if strcmp(sequence, 'acb')
    shift = -shift;
end
Vph = Vline/sqrt(3) * exp(1j*[0; -shift; shift]);
end
