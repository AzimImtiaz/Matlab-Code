function r = patchReference(file)
%PATCHREFERENCE  Method-of-moments reference for the 2.45 GHz patch (slow).
%   Needs Antenna Toolbox and takes several minutes. Writes frequency,
%   impedance and broadside directivity to FILE. The main script only reads
%   the stored file; run this function again to reproduce it.
p = patchDesign(2.45e9, 2.2, 1.588e-3);  f = linspace(2.34e9, 2.44e9, 9).';
sheet = dielectric('Name', 'duroid', 'EpsilonR', 2.2, 'LossTangent', 0, 'Thickness', 1.588e-3);
a = patchMicrostrip('Length', p.L, 'Width', p.W, 'Height', 1.588e-3, 'Substrate', sheet, ...
    'GroundPlaneLength', 2*p.L, 'GroundPlaneWidth', 2*p.W, 'FeedOffset', [p.L/4 0]);
Z = impedance(a, f);  D = pattern(a, 2.39e9, 0, 90);                          % along the normal
r = table(f/1e9, real(Z(:)), imag(Z(:)), repmat(D, numel(f), 1), 'VariableNames', {'f_GHz', 'R_ohm', 'X_ohm', 'D_normal_dBi'});
writetable(r, file);
end
