function d = transformerData()
%TRANSFORMERDATA  Nameplate and test readings of a 50 kVA transformer (SI units).
%   Ratings and readings are those of Example 2.6 in Umans, Electric
%   Machinery, 7th ed., whose published answers are used in the tests.
d.S  = 50e3;                        % rated apparent power         [VA]
d.VH = 2400;                        % high-voltage winding         [V rms]
d.VL = 240;                         % low-voltage winding          [V rms]
d.f  = 60;                          % frequency                    [Hz]

% Open-circuit test: low-voltage side energised, high-voltage side open
d.oc = struct('V', 240, 'I', 5.41, 'P', 186);
% Short-circuit test: high-voltage side energised, low-voltage side shorted
d.sc = struct('V', 48, 'I', 20.8, 'P', 617);

% Core saturation. The tests above say nothing about it, so these are
% ASSUMED typical values, used only for the inrush study.
d.kneeFlux  = 1.2;                  % flux where saturation starts [pu]
d.satSlope  = 0.32;                 % d(flux)/d(current) beyond it [pu]
d.residual  = 0.5;                  % residual flux in worst case  [pu]
end
