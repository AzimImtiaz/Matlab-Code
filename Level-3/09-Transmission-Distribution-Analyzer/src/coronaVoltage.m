function V = coronaVoltage(c, p, options)
%CORONAVOLTAGE  Critical disruptive line voltage in V (RMS), Peek's formula.
%   Single conductor per phase. Options: pressure (cm Hg), temperature (degC)
%   and surface factor.
arguments
    c (1,1) struct
    p (1,1) struct
    options.pressure (1,1) double {mustBePositive} = 76
    options.temperature (1,1) double = 30
    options.surface (1,1) double {mustBeInRange(options.surface, 0, 1)} = 0.85
end
density = 3.92*options.pressure/(273 + options.temperature);
V = sqrt(3)*3e6/sqrt(2)*options.surface*density*c.radius*log(p.gmd/c.radius);
end
