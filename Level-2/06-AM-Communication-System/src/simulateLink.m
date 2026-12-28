function snr = simulateLink(type, detector, p, m, t, gammaDb)
%SIMULATELINK  Output SNR of a link with white noise.
%   gammaDb is S/(N0*W): received power over the noise in the message
%   bandwidth, so that all systems are compared at equal received power.
s = modulate(type, m, t, p.fc, p.mu);
S = mean(s.^2);
N0 = S/(p.W*10^(gammaDb/10));
r = s + sqrt(N0*p.fs/2)*randn(size(s));         % two-sided density N0/2
low = p.fc - p.W*(~strcmp(type, 'SSB'));
r = bandFilter(r, p.fs, low, p.fc + p.W);       % receiver input filter
if strcmp(detector, 'envelope')
    y = envelopeDetector(r, p);
else
    y = coherentDetector(r, t, p, 0);
    y = y - mean(y);
end
snr = measureSNR(y, m);
end
