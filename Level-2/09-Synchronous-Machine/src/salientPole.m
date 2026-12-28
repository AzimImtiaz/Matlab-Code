function r = salientPole(xd, xq, V, I, phi)
%SALIENTPOLE  Excitation voltage and power angle of a salient-pole generator [pu].
%   phi: angle by which the current lags the voltage [rad].
Eq = V + 1i*xq*I*exp(-1i*phi);                  % lies on the quadrature axis
r.delta = angle(Eq);
r.id = I*sin(r.delta + phi);
r.iq = I*cos(r.delta + phi);
r.E = abs(Eq) + (xd - xq)*r.id;
end
