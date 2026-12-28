function L = polarisationLoss(wave, antenna)
%POLARISATIONLOSS  Part of the power received (0...1).
%   WAVE is the Jones vector of the incoming wave, ANTENNA that of the wave which
%   the receiving antenna would transmit; both seen by a viewer in front of
%   their own direction of travel.
a = antenna(:);  a(1) = -a(1);                    % the two directions of travel are opposite: x is mirrored
L = abs(wave(:).'*a)^2/(norm(wave)^2*norm(a)^2);
end
