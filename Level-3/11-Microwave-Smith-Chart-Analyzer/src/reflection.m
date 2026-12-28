function r = reflection(Z, Z0)
%REFLECTION  Load quantities on a line of real reference impedance Z0.
%   r.gamma, r.vswr, r.returnLoss and r.mismatchLoss in dB, r.absorbed = part
%   of the incident power taken by the load, r.zmin and r.zmax = distance of the
%   first voltage minimum and maximum from the load in wavelengths. Z may be Inf.
arguments
    Z double
    Z0 (1,1) double {mustBePositive}
end
g = (Z - Z0)./(Z + Z0);  g(isinf(Z)) = 1;
m = abs(g);  r.gamma = g;  r.vswr = (1 + m)./(1 - m);  r.vswr(m >= 1) = Inf;
r.returnLoss = 0 - 20*log10(m);  r.absorbed = 1 - m.^2;  r.mismatchLoss = -10*log10(max(r.absorbed, 0));
r.zmax = mod(angle(g)/(4*pi), 0.5);  r.zmin = mod(angle(g)/(4*pi) + 0.25, 0.5);
end
