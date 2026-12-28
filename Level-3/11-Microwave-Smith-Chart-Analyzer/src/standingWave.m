function [V, I] = standingWave(z, ZL, Z0, gamma)
%STANDINGWAVE  Phasors at the distance Z from the load, incident wave 1 V there.
%   Z in m and GAMMA in 1/m, or Z in wavelengths and GAMMA = 2j*pi.
g = (ZL - Z0)/(ZL + Z0);  if isinf(ZL), g = 1; end
V = exp(gamma*z) + g*exp(-gamma*z);  I = (exp(gamma*z) - g*exp(-gamma*z))/Z0;
end
