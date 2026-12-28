function v = strainBridge(strain, arms, options)
%STRAINBRIDGE  Output of a Wheatstone bridge with 1, 2 or 4 active gauges in V.
%   Neighbouring gauges see opposite strain. LEAD is the resistance of one
%   lead wire of a quarter bridge in two-wire connection; TEMPERATURE is the
%   resistance change of all gauges through heat (relative).
arguments
    strain double
    arms (1,1) double {mustBeMember(arms, [1 2 4])} = 4
    options.supply (1,1) double {mustBePositive} = 5
    options.gaugeFactor (1,1) double = 2.1
    options.resistance (1,1) double {mustBePositive} = 350
    options.lead (1,1) double {mustBeNonnegative} = 0
    options.temperature (1,1) double = 0
end
d = options.gaugeFactor*strain;  h = options.temperature;  R = options.resistance;
r1 = R*(1 + d + h) + 2*options.lead;              % active
r2 = R*(1 - d*(arms >= 2) + h*(arms >= 2));       % neighbour in the same half
r3 = R*(1 + d*(arms == 4) + h*(arms == 4));       % opposite
r4 = R*(1 - d*(arms == 4) + h*(arms == 4));
v = options.supply*(r1./(r1 + r2) - r4./(r3 + r4));
end
