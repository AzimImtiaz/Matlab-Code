function i = losslessInrushPeak(c, angleDeg, residual)
%LOSSLESSINRUSHPEAK  Peak inrush current [A] with resistance neglected.
%   Integrating the supply voltage gives a peak total flux of
%   residual + cos(angle) + 1 per unit. Flux above the knee is carried by the
%   saturated core and the leakage inductance, L1 + Lsat.
L1 = imag(c.Z1)/c.Zbase;
iKnee = c.d.kneeFlux/c.Xm_pu;
peakFlux = residual + cosd(angleDeg) + 1;
i = iKnee + (peakFlux - c.d.kneeFlux - L1*iKnee)/(c.d.satSlope + L1);
i = max(i, peakFlux/(c.Xm_pu + L1))*sqrt(2)*c.I;
end
