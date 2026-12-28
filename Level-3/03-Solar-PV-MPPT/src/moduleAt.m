function q = moduleAt(m, G, T)
%MODULEAT  Single-diode parameters at irradiance G [W/m^2], cell temperature T [K].
%   The photocurrent grows with irradiance. I0 is chosen so that the open-
%   circuit voltage follows the data-sheet temperature coefficient.
arguments
    m (1,1) struct
    G (1,1) double {mustBeNonnegative, mustBeFinite}
    T (1,1) double {mustBePositive, mustBeFinite}
end
dT = T - m.Tref;
q.a = m.n*m.Ns*thermalVoltage(T);
q.Iph = (m.Iph + m.Ki*dT)*G/m.Gref;
Voc = m.Voc + m.Kv*dT;
q.I0 = (m.Iph + m.Ki*dT - Voc/m.Rsh)/(exp(Voc/q.a) - 1);
q.Rs = m.Rs;  q.Rsh = m.Rsh;
end
