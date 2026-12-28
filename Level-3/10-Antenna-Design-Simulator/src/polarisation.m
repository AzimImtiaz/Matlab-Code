function p = polarisation(E)
%POLARISATION  Ellipse of a plane wave from its Jones vector E = [Ex; Ey].
%   Wave towards the viewer (+z), time factor exp(j w t). p.axialRatio (Inf for
%   linear), p.tilt in degrees and p.sense: 'linear', 'right' or 'left' (IEEE).
arguments
    E (2,1) double
end
if norm(E) == 0, error('polarisation:zero', 'The field is zero.'); end
s0 = sum(abs(E).^2);  s1 = abs(E(1))^2 - abs(E(2))^2;  s2 = 2*real(E(1)*conj(E(2)));  s3 = 2*imag(conj(E(1))*E(2));
chi = asin(max(min(s3/s0, 1), -1))/2;             % ellipticity from the Stokes parameters
p.tilt = rad2deg(atan2(s2, s1)/2);  p.axialRatio = 1/abs(tan(chi));  p.sense = 'linear';
if abs(chi) < 1e-9, p.axialRatio = Inf; elseif chi < 0, p.sense = 'right'; else, p.sense = 'left'; end
end
