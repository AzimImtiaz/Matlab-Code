function r = thyristorPulse(d, V, R, L, tGate, t)
%THYRISTORPULSE  Turn-on of a thyristor feeding R and L from a DC voltage V.
%   The gate pulse lasts tGate. If the current has not reached the latching
%   level when the pulse ends, the thyristor turns off again.
tau = L/(R + d.r);  Iend = (V - d.V0)/(R + d.r);
i = Iend*(1 - exp(-t/tau));
r.latched = Iend*(1 - exp(-tGate/tau)) >= d.Ilatch;
if ~r.latched, i(t > tGate) = 0; end
r.i = i;
r.minPulse = -tau*log(1 - d.Ilatch/Iend);        % shortest pulse that latches
end
