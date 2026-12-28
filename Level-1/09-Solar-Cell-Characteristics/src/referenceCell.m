function cell = referenceCell()
%REFERENCECELL Illustrative parameters of one crystalline-silicon cell.
%   These are typical textbook magnitudes for a cell of about 240 cm^2.
%   They are not measurements and do not describe a particular product.
cell.Isc = 9.0;          % short-circuit current at reference (A)
cell.Voc = 0.62;         % open-circuit voltage at reference (V)
cell.n = 1.2;            % diode ideality factor
cell.Rs = 0.004;         % series resistance (ohm)
cell.Rsh = 10;           % shunt resistance (ohm)
cell.alphaIsc = 0.0045;  % temperature coefficient of Isc (A/K), 0.05 %/K
cell.Eg = 1.12;          % silicon band gap (eV), taken as constant
cell.Gref = 1000;        % reference irradiance (W/m^2)
cell.Tref = 298.15;      % reference temperature (K)
end
