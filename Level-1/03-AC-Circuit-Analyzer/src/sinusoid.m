function x = sinusoid(phasorRms, f, t)
%SINUSOID Time waveform of an RMS phasor: sqrt(2)*|X|*cos(2*pi*f*t + angle X).
arguments
    phasorRms (1,1) double {mustBeFinite}
    f (1,1) double {mustBePositive, mustBeFinite}
    t double
end
x = sqrt(2) * abs(phasorRms) * cos(2*pi*f*t + angle(phasorRms));
end
