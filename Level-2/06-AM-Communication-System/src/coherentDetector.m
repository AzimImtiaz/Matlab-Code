function y = coherentDetector(r, t, p, phase)
%COHERENTDETECTOR  Multiply by a local carrier and low-pass filter.
%   phase is the error of the local carrier [rad].
y = bandFilter(2*r.*cos(2*pi*p.fc*t + phase), p.fs, 0, p.W);
end
