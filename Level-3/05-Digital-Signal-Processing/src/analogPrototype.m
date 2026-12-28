function [p, k] = analogPrototype(type, order, ripple)
%ANALOGPROTOTYPE  Poles and gain of a low-pass with cutoff 1 rad/s, no zeros.
%   'butterworth': -3 dB at 1 rad/s. 'chebyshev': RIPPLE dB pass-band ripple
%   up to 1 rad/s.
arguments
    type (1,:) char
    order (1,1) double {mustBeInteger, mustBePositive}
    ripple (1,1) double {mustBePositive} = 1
end
theta = pi*(2*(1:order) - 1)/(2*order);
switch type
    case 'butterworth'
        p = -sin(theta) + 1i*cos(theta);  k = 1;
    case 'chebyshev'
        e = sqrt(10^(ripple/10) - 1);  v = asinh(1/e)/order;
        p = -sinh(v)*sin(theta) + 1i*cosh(v)*cos(theta);
        k = real(prod(-p));
        if mod(order, 2) == 0, k = k/sqrt(1 + e^2); end
    otherwise, error('analogPrototype:type', 'Unknown prototype "%s".', type);
end
end
