function m = fitModule(m)
%FITMODULE  Find Iph, I0, Rs and Rsh of the single-diode model from a data sheet.
%   For a given Rs, the three points (0, Isc), (Voc, 0) and (Vmp, Imp) give
%   three equations that are linear in Iph, I0 and 1/Rsh. Rs itself follows
%   from the fourth condition, dP/dV = 0 at the maximum power point.
a = m.n*m.Ns*thermalVoltage(m.Tref);
Rs = fzero(@(r) slopeError(m, a, r), [0.01 0.6]);
[~, x] = slopeError(m, a, Rs);
m.Rs = Rs;  m.Iph = x(1);  m.I0 = x(2);  m.Rsh = 1/x(3);
end

function [e, x] = slopeError(m, a, Rs)
V = [0 m.Voc m.Vmp].';  I = [m.Isc 0 m.Imp].';
Vd = V + I*Rs;                                   % voltage across the diode
x = [ones(3, 1), -(exp(Vd/a) - 1), -Vd]\I;
g = x(2)/a*exp(Vd(3)/a) + x(3);                  % conductance of diode and shunt
dIdV = -g/(1 + g*Rs);
e = m.Imp + m.Vmp*dIdV;                          % dP/dV = I + V dI/dV
end
