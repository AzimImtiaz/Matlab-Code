function m = material(name)
%MATERIAL  Parameters of a semiconductor (SI units, energies in eV).
%   Eg(T) = Eg0 - a T^2/(T + b). Nc and Nv at 300 K. Al0.3Ga0.7As uses the
%   usual linear interpolation formulas.
%            Eg0     a         b    Nc300    Nv300    chi   er
switch name
    case 'Si',     v = [1.170  4.730e-4  636  2.86e25  2.66e25  4.05  11.7];
    case 'Ge',     v = [0.7437 4.774e-4  235  1.04e25  6.0e24   4.00  16.0];
    case 'GaAs',   v = [1.519  5.405e-4  204  4.7e23   7.0e24   4.07  12.9];
    case 'AlGaAs', v = [1.893  5.405e-4  204  6.5e23   1.12e25  3.74  12.05];
    otherwise, error('material:unknown', 'Unknown material "%s".', name);
end
m = struct('name', name, 'Eg0', v(1), 'a', v(2), 'b', v(3), 'Nc300', v(4), 'Nv300', v(5), 'chi', v(6), 'er', v(7));
m.Eg = @(T) m.Eg0 - m.a*T.^2./(T + m.b);
m.Nc = @(T) m.Nc300*(T/300).^1.5;  m.Nv = @(T) m.Nv300*(T/300).^1.5;
kT = @(T) 8.617333262e-5*T;                       % eV
m.ni = @(T) sqrt(m.Nc(T).*m.Nv(T)).*exp(-m.Eg(T)./(2*kT(T)));
end
