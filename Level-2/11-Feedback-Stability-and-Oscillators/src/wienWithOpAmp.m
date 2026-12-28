function [f, K] = wienWithOpAmp(f0, GBW)
%WIENWITHOPAMP  Frequency [Hz] and gain needed with a one-pole op-amp.
%   Characteristic equation (x^2 + 3*x + 1)*(1 + x*K*g) = K*x, with x = s*R*C
%   and g = f0/GBW, evaluated at the border x = j*y.
g = f0/GBW;
y2 = @(K) 1/(1 + 3*K*g);
K = fzero(@(K) 3 + K*g*(1 - y2(K)) - K, [3 - 1e-9, 3/max(1 - g, 0.05) + 1]);
f = f0*sqrt(y2(K));
end
