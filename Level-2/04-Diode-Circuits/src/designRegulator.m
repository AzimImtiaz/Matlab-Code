function s = designRegulator(p, Vmin, Vmax)
%DESIGNREGULATOR  Series resistor for input Vmin..Vmax and load 0..ILmax.
%   Upper limit: enough current is left for the Zener at Vmin and full load.
%   Lower limit: the Zener rating is respected at Vmax and no load.
VzLow = p.Vz0 + p.rz*p.IzMin;
s.Rmax = (Vmin - VzLow)/(p.ILmax + p.IzMin);
IzMax = (-p.Vz0 + sqrt(p.Vz0^2 + 4*p.rz*p.PzMax))/(2*p.rz);  % Vz*Iz = Pmax
s.Rmin = (Vmax - p.Vz0 - p.rz*IzMax)/IzMax;
e12 = [10 12 15 18 22 27 33 39 47 56 68 82];
values = reshape(e12.'*10.^(0:3), 1, []);
s.R = max(values(values <= s.Rmax));            % largest standard value
if isempty(s.R) || s.R < s.Rmin
    error('designRegulator:impossible', 'No E12 resistor meets both limits.');
end
s.PR = (Vmax - VzLow)^2/s.R;                    % resistor dissipation bound
end
