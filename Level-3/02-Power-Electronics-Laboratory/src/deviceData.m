function d = deviceData()
%DEVICEDATA  Assumed typical 600 V silicon devices for the device comparison.
%   Conduction: v = V0 + r i. Switching energies grow linearly with current.
d.diode     = struct('V0', 0.9, 'r', 0.015);
d.thyristor = struct('V0', 1.0, 'r', 0.010, 'Ilatch', 0.15, 'Ihold', 0.08);
d.mosfet    = struct('V0', 0.0, 'r', 0.100, 'Esw', 12e-6);  % loss energy per ampere [J/A]
d.igbt      = struct('V0', 0.9, 'r', 0.025, 'Esw', 60e-6);  % slower: current tail
end
