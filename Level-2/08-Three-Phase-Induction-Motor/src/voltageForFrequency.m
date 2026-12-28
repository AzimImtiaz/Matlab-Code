function V = voltageForFrequency(m, f, law)
%VOLTAGEFORFREQUENCY  Line voltage of a variable-frequency drive [V].
%   'constant'  V/f constant
%   'boosted'   the voltage that keeps the pull-out torque at its rated value,
%               which compensates for the drop in the stator resistance
V = m.V*f/m.f;
if strcmp(law, 'boosted')
    ratio = arrayfun(@(q) maximumTorque(m).T/maximumTorque(m, m.V*q/m.f, q).T, f);
    V = V.*sqrt(ratio);                         % torque varies with V^2
elseif ~strcmp(law, 'constant')
    error('voltageForFrequency:law', 'Unknown law "%s".', law);
end
end
