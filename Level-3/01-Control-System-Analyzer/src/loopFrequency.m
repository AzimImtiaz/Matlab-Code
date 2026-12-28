function [mag, phase] = loopFrequency(G, w)
%LOOPFREQUENCY  Magnitude and continuous phase [deg] of G(jw), w > 0.
%   The phase is the sum of the angles of all poles and zeros, so it has no
%   artificial jumps of 360 degrees.
arguments
    G (1,1) struct
    w double {mustBePositive}
end
mag = abs(evalTf(G, 1i*w));
phase = zeros(size(w)) - 180*(G.num(1) < 0);
for z = roots(G.num).', phase = phase + rootAngle(z, w); end
for p = roots(G.den).', phase = phase - rootAngle(p, w); end
end

function a = rootAngle(r, w)                    % angle of (jw - r) in degrees
if real(r) > 0, a = 180 - atand((w - imag(r))/real(r));
else,           a = atan2d(w - imag(r), -real(r)); end
end
