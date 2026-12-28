function d = makeDatasets(seed)
%MAKEDATASETS Synthetic measurement data with a known true law plus noise.
%   The data are simulated, not measured. Knowing the true law lets the fits
%   be judged against the right answer. The same SEED gives the same data.
%     resistor   I = V/R, R = 100 ohm, noise 0.8 mA RMS
%     wire       R(T) = 10*(1 + 4e-3*T + 6e-6*T^2) ohm, noise 0.05 ohm RMS
arguments
    seed (1,1) double {mustBeInteger, mustBeNonnegative} = 42
end
s = RandStream('mt19937ar', 'Seed', seed);
d.resistor.V = (0.5:0.5:10).';
d.resistor.I = d.resistor.V/100 + 0.8e-3*randn(s, 20, 1);
d.wire.T = (0:10:300).';
d.wire.truth = @(T) 10*(1 + 4e-3*T + 6e-6*T.^2);
d.wire.R = d.wire.truth(d.wire.T) + 0.05*randn(s, 31, 1);
end
