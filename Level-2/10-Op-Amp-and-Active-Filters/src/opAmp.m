function a = opAmp(name)
%OPAMP  Typical data of two common operational amplifiers.
%   A0 open-loop gain, GBW gain-bandwidth product [Hz], SR slew rate [V/s],
%   Ro open-loop output resistance [ohm].
switch name
    case '741',  a = struct('A0', 2e5, 'GBW', 1e6, 'SR', 0.5e6, 'Ro', 75);
    case 'TL07x', a = struct('A0', 2e5, 'GBW', 3e6, 'SR', 13e6, 'Ro', 125);
    otherwise, error('opAmp:name', 'Unknown amplifier "%s".', name);
end
a.name = name;
end
