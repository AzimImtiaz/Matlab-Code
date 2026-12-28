function n = ecgNoise(kind, t, seed, mains)
%ECGNOISE  Typical ECG interference in mV.
%   'baseline'  breathing and electrode movement, below 0.4 Hz
%   'mains'     50 Hz with a third harmonic; MAINS is the true frequency
%   'muscle'    white noise above 20 Hz with 0.03 mV RMS
arguments
    kind (1,:) char
    t (1,:) double
    seed (1,1) double = 1
    mains (1,1) double {mustBePositive} = 50
end
s = RandStream('mt19937ar', 'Seed', seed);
switch kind
    case 'baseline'
        n = 0.35*sin(2*pi*0.15*t + 1) + 0.15*sin(2*pi*0.33*t) + 0.1*sin(2*pi*0.05*t + 2);
    case 'mains'
        n = 0.20*sin(2*pi*mains*t + 0.4) + 0.03*sin(2*pi*3*mains*t);
    case 'muscle'
        fs = 1/(t(2) - t(1));
        n = applySections(butterworthSections(2, 20, fs, 'high'), randn(s, size(t)));
        n = 0.03*n/rms(n);
    otherwise, error('ecgNoise:kind', 'Unknown interference "%s".', kind);
end
end
