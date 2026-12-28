function p = cellParameters(cell, G, T)
%CELLPARAMETERS Single-diode parameters at irradiance G (W/m^2), cell temp T (K).
%   Reference values follow from the two end points of the I-V curve:
%     at V = 0 (diode current negligible):  Iph = Isc*(1 + Rs/Rsh)
%     at I = 0:                             I0 = (Iph - Voc/Rsh)/(exp(Voc/(n*Vt)) - 1)
%   They are then scaled with irradiance and temperature:
%     Iph(G,T) = [Iph_ref + alpha*(T - Tref)] * G/Gref
%     I0(T)    = I0_ref * (T/Tref)^3 * exp(Eg/(n*k)*(1/Tref - 1/T))
arguments
    cell (1,1) struct
    G (1,1) double {mustBeNonnegative, mustBeFinite}
    T (1,1) double {mustBePositive, mustBeFinite}
end
q = 1.602176634e-19;                     % electron charge (C)
k = 1.380649e-23;                        % Boltzmann constant (J/K)
VtRef = k*cell.Tref/q;
IphRef = cell.Isc * (1 + cell.Rs/cell.Rsh);
I0Ref = (IphRef - cell.Voc/cell.Rsh) / (exp(cell.Voc/(cell.n*VtRef)) - 1);

p.Iph = (IphRef + cell.alphaIsc*(T - cell.Tref)) * G/cell.Gref;
p.I0 = I0Ref * (T/cell.Tref)^3 * exp(q*cell.Eg/(cell.n*k) * (1/cell.Tref - 1/T));
p.a = cell.n * k*T/q;                    % modified thermal voltage n*Vt (V)
p.Rs = cell.Rs;
p.Rsh = cell.Rsh;
end
