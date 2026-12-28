function o = optimumPoints(c)
%OPTIMUMPOINTS  Closed-form results of the approximate circuit.
%   o.xMaxEff   load fraction where copper loss equals core loss, which is
%               where efficiency is highest
%   o.pfMaxReg  lagging power factor of highest regulation (phi = angle of Zeq)
%   o.pfZeroReg leading power factor (negative) of zero regulation, full load
Z = c.Req + 1i*c.Xeq;
o.xMaxEff  = sqrt(c.d.oc.P/(c.I^2*c.Req));
o.pfMaxReg = cos(angle(Z));
% |V + I*Z| = V  =>  cos(angle(Z) - phi) = -I|Z|/(2V)
phi = angle(Z) - acos(-c.I*abs(Z)/(2*c.d.VH));
o.pfZeroReg = -cos(phi);
end
