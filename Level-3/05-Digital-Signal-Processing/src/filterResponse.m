function [H, phase, delay] = filterResponse(b, a, f, fs)
%FILTERRESPONSE  H at the frequencies F, unwrapped phase in rad, group delay in samples.
arguments
    b (1,:) double
    a (1,:) double
    f (1,:) double
    fs (1,1) double {mustBePositive}
end
zi = exp(-2i*pi*f/fs);
B = polyval(fliplr(b), zi);  A = polyval(fliplr(a), zi);
H = B./A;  phase = unwrap(angle(H));
ramp = @(c) polyval(fliplr((0:numel(c)-1).*c), zi);
delay = real(ramp(b)./B - ramp(a)./A);           % -d(phase)/d(omega)
end
