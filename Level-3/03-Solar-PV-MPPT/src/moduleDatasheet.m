function m = moduleDatasheet()
%MODULEDATASHEET  Kyocera KC200GT, 200 W multicrystalline module (54 cells).
%   Data-sheet values at 1000 W/m^2 and 25 deg C, as used by Villalva, Gazoli
%   and Filho, "Comprehensive approach to modeling and simulation of
%   photovoltaic arrays", IEEE Trans. Power Electronics 24 (2009) 1198-1208.
%   The ideality factor 1.3 is their choice too; it is not a data-sheet value.
m.Isc = 8.21;               % short-circuit current                    [A]
m.Voc = 32.9;               % open-circuit voltage                     [V]
m.Imp = 7.61;               % current at maximum power                 [A]
m.Vmp = 26.3;               % voltage at maximum power                 [V]
m.Ki = 0.0032;              % temperature coefficient of Isc           [A/K]
m.Kv = -0.123;              % temperature coefficient of Voc           [V/K]
m.Ns = 54;                  % cells in series
m.n = 1.3;                  % diode ideality factor
m.Gref = 1000;  m.Tref = 298.15;                 % [W/m^2], [K]
end
