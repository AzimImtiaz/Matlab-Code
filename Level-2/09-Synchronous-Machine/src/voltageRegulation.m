function [reg, If] = voltageRegulation(g, I, phi, method)
%VOLTAGEREGULATION  Regulation in per unit and the field current for a load.
%   I armature current [A], phi angle by which it lags the voltage [rad].
%   method  'emf'     all armature reaction as reactance, no saturation
%           'mmf'     all armature reaction as field current, no leakage
%           'potier'  leakage as reactance, the rest as field current
V = g.V/sqrt(3);
i = I*exp(-1i*phi);
if strcmp(method, 'emf')
    E = abs(V + i*(g.Ra + 1i*synchronousReactance(g).unsaturated));
    reg = E/V - 1;
    If = sqrt(3)*E/g.airGap;
    return
end
switch method
    case 'mmf',    Xl = 0;
    case 'potier', Xl = g.Xl;
    otherwise, error('voltageRegulation:method', 'Unknown method "%s".', method);
end
Er = V + i*(g.Ra + 1i*Xl);                      % voltage made by the air-gap flux
Fr = fieldForVoltage(g, sqrt(3)*abs(Er));       % field current that this flux needs
Fa = I/g.scc - sqrt(3)*I*Xl/g.airGap;           % armature reaction, from the short circuit
F = 1i*Fr*exp(1i*angle(Er)) - Fa*exp(-1i*phi);  % flux leads its voltage by 90 degrees
If = abs(F);
reg = voltageForField(g, If)/g.V - 1;
end
