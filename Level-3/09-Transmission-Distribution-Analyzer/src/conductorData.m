function c = conductorData()
%CONDUCTORDATA  ACSR "Drake" 26/7 (795 kcmil), typical catalogue values, SI.
c.name = 'ACSR Drake';
c.radius = 14.07e-3;        % m, outer radius
c.gmr = 11.37e-3;           % m, geometric mean radius (0.0373 ft)
c.Rdc20 = 7.02e-5;          % ohm/m at 20 degC
c.alphaR = 0.00403;         % 1/K, resistance
c.area = 468.5e-6;          % m^2, total
c.mass = 1.628;             % kg/m
c.strength = 140.1e3;       % N, rated tensile strength
c.E = 75.5e9;               % Pa, final modulus
c.alpha = 18.9e-6;          % 1/K, expansion
end
