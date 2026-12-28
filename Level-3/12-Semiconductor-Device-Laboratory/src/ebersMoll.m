function r = ebersMoll(b, VBE, VBC, early)
%EBERSMOLL  Terminal currents of an npn transistor (transport form).
%   B from BJTGUMMEL or a struct with Is, betaF, betaR, Vt, VA. IE is positive
%   out of the emitter. EARLY switches the Early effect on.
%   r.region: 1 cut-off, 2 active, 3 saturation, 4 reverse active.
if nargin < 4, early = false; end
f = b.Is*expm1(VBE/b.Vt);  g = b.Is*expm1(VBC/b.Vt);  k = 1;
if early, k = max(1 - VBC/b.VA, 0); end
r.IC = (f - g).*k - g/b.betaR;  r.IB = f/b.betaF + g/b.betaR;  r.IE = r.IC + r.IB;
r.region = 1 + (VBE > 0 & VBC <= 0) + 2*(VBE > 0 & VBC > 0) + 3*(VBE <= 0 & VBC > 0);
end
