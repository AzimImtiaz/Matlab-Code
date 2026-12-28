function y = envelopeDetector(r, p)
%ENVELOPEDETECTOR  Ideal envelope sqrt(r^2 + rh^2), DC removed, low-pass.
e = hypot(r, hilbertTransform(r));
y = bandFilter(e - mean(e), p.fs, 0, p.W);
end
