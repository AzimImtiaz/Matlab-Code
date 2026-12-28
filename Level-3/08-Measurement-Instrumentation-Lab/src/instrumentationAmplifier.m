function r = instrumentationAmplifier(Rg, mismatch, options)
%INSTRUMENTATIONAMPLIFIER  Three op-amp circuit: gain, common-mode gain, CMRR.
%   MISMATCH is the relative error of one resistor of the difference stage.
arguments
    Rg (1,1) double {mustBePositive}
    mismatch (1,1) double = 0
    options.R1 (1,1) double {mustBePositive} = 24.9e3
    options.R (1,1) double {mustBePositive} = 10e3
end
R = options.R;  R4 = R*(1 + mismatch);
r.first = 1 + 2*options.R1/Rg;                    % differential gain of the input stage
stage = @(va, vb) vb*R4/(R + R4)*2 - va;          % difference amplifier with gain 1
r.gain = r.first*(stage(-0.5, 0.5));
r.commonMode = stage(1, 1);
r.cmrr = 20*log10(abs(r.gain/r.commonMode));
end
