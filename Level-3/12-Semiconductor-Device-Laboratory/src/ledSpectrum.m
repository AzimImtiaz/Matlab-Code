function r = ledSpectrum(Eg, T)
%LEDSPECTRUM  Spontaneous emission of a direct semiconductor.
%   Density of states sqrt(E - Eg) times the Boltzmann factor. r.E (eV),
%   r.wavelength (m), r.S per energy (maximum 1), r.width in eV and in m (FWHM).
c = constants();  kT = c.k*T/c.q;  r.E = Eg + kT*linspace(0, 12, 6001);
s = sqrt(r.E - Eg).*exp(-(r.E - Eg)/kT);  r.S = s/max(s);  r.wavelength = c.h*c.c./(c.q*r.E);
k = find(r.S >= 0.5);  r.width = r.E(k(end)) - r.E(k(1));  r.widthWavelength = r.wavelength(k(1)) - r.wavelength(k(end));
[~, j] = max(s);  r.peak = r.wavelength(j);  r.peakEnergy = r.E(j);
end
