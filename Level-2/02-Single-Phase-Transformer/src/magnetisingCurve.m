function [flux, current] = magnetisingCurve(c)
%MAGNETISINGCURVE  Points of the piecewise-linear core curve in per unit.
%   The unsaturated slope comes from the open-circuit test. The knee and the
%   saturated slope are assumptions, see transformerData. Bases are PEAK
%   values: sqrt(2)*VH/w for flux linkage and sqrt(2)*I for current.
iKnee = c.d.kneeFlux/c.Xm_pu;
flux    = [0, c.d.kneeFlux, c.d.kneeFlux + c.d.satSlope*(1 - iKnee)];
current = [0, iKnee, 1];
end
