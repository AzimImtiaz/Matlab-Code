function y = reconstruct(x, fs, t, method)
%RECONSTRUCT  Continuous signal at times T from samples X taken at rate FS.
%   METHOD 'sinc' is ideal interpolation with the available samples, 'hold' is
%   the staircase of a real DAC. The first sample belongs to t = 0.
arguments
    x (1,:) double
    fs (1,1) double {mustBePositive}
    t (1,:) double
    method (1,:) char {mustBeMember(method, {'sinc', 'hold'})} = 'sinc'
end
if strcmp(method, 'hold')
    y = x(min(max(floor(t*fs + 1e-9) + 1, 1), numel(x)));
else
    u = pi*(t.'*fs - (0:numel(x)-1));
    s = sin(u)./u;  s(u == 0) = 1;
    y = (s*x.').';
end
end
