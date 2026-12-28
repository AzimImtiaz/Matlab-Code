function n = minimumOrder(type, passEdge, stopEdge, ripple, attenuation, fs)
%MINIMUMORDER  Smallest order of a digital low-pass that meets a specification.
%   For 'butterworth' the cutoff must then be placed so that the loss at
%   PASSEDGE is RIPPLE dB; for 'chebyshev' the cutoff is PASSEDGE.
d = sqrt((10^(attenuation/10) - 1)/(10^(ripple/10) - 1));
r = tan(pi*stopEdge/fs)/tan(pi*passEdge/fs);
switch type
    case 'butterworth', n = ceil(log(d)/log(r));
    case 'chebyshev',   n = ceil(acosh(d)/acosh(r));
    otherwise, error('minimumOrder:type', 'Unknown filter "%s".', type);
end
end
