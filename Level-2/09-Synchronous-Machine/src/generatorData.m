function g = generatorData()
%GENERATORDATA  45 kVA, 220 V, 60 Hz, six-pole, star-connected generator.
%   Test readings: Fitzgerald, Kingsley and Umans, Electric Machinery,
%   synchronous reactance example. Items marked ASSUMED are typical values.
g.S = 45e3;  g.V = 220;  g.f = 60;  g.p = 3;    % p = pole PAIRS
g.airGap = 202/2.20;    % slope of the air-gap line         [V line / A field]
g.IfRated = 2.84;       % field current for 220 V, no load  [A]
g.scc = 152/2.84;       % slope of short-circuit line       [A armature / A field]
g.n  = 7;               % exponent of the saturation term   (ASSUMED)
g.Ra = 0.02;            % armature resistance               [ohm] (ASSUMED)
g.Xl = 0.1*g.V^2/g.S;   % leakage reactance, 0.1 per unit   [ohm] (ASSUMED)
g.a  = g.IfRated - g.V/g.airGap;                % extra field current at 220 V
g.I  = g.S/(sqrt(3)*g.V);                       % rated current [A]
end
