function x = reconstruct(ts, xs, t, method)
%RECONSTRUCT  Continuous signal from uniform samples.
%   'sinc'  ideal low-pass filter (Whittaker-Shannon)
%   'hold'  zero-order hold, as in a digital-to-analogue converter
fs = 1/(ts(2) - ts(1));
switch method
    case 'sinc'
        a = pi*(fs*(t(:) - ts(:).'));
        k = sin(a)./a;
        k(abs(a) < 1e-12) = 1;
        x = reshape(k*xs(:), size(t));
    case 'hold'
        k = min(max(floor((t - ts(1))*fs + 1e-9) + 1, 1), numel(xs));
        x = reshape(xs(k), size(t));
    otherwise
        error('reconstruct:method', 'Unknown method "%s".', method);
end
end
