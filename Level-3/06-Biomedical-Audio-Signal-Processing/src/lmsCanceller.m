function [e, w] = lmsCanceller(x, f0, fs, mu)
%LMSCANCELLER  Adaptive cancellation of a sine with known frequency.
%   A sine and a cosine at F0 are scaled by two weights so that the remaining
%   power is smallest. The result behaves like a notch with the bandwidth
%   MU*fs/pi in Hz, whose centre is F0.
arguments
    x (1,:) double
    f0 (1,1) double {mustBePositive}
    fs (1,1) double {mustBePositive}
    mu (1,1) double {mustBeInRange(mu, 0, 1, 'exclusive')} = 0.005
end
n = 0:numel(x)-1;  r = [sin(2*pi*f0*n/fs); cos(2*pi*f0*n/fs)];
w = zeros(2, numel(x) + 1);  e = zeros(size(x));
for k = 1:numel(x)
    e(k) = x(k) - w(1,k)*r(1,k) - w(2,k)*r(2,k);
    w(:,k+1) = w(:,k) + 2*mu*e(k)*r(:,k);
end
end
