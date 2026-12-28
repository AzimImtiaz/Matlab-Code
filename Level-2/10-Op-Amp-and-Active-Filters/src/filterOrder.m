function n = filterOrder(type, spec)
%FILTERORDER  Lowest order that meets the specification.
%   spec.fp, spec.Ap passband edge [Hz] and ripple [dB];
%   spec.fs, spec.As stopband edge [Hz] and attenuation [dB].
k = sqrt((10^(spec.As/10) - 1)/(10^(spec.Ap/10) - 1));
r = spec.fs/spec.fp;
switch type
    case 'butterworth', n = ceil(log(k)/log(r));
    case 'chebyshev',   n = ceil(acosh(k)/acosh(r));
    otherwise, error('filterOrder:type', 'Unknown filter type "%s".', type);
end
end
