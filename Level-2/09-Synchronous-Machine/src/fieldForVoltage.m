function If = fieldForVoltage(g, E)
%FIELDFORVOLTAGE  Open-circuit characteristic: field current [A] for a line voltage [V].
%   Air-gap line plus a saturation term that passes through the rated point.
If = E/g.airGap + g.a*(E/g.V).^g.n;
end
