function s = loadPoint(c, x, pf)
%LOADPOINT  Operation with rated secondary voltage at the load terminals.
%   x   load as a fraction of rated kVA
%   pf  power factor, positive = lagging, negative = leading, e.g. -0.8
%   Inputs may be arrays of compatible size. s has the exact T-circuit result
%   and, with suffix A, the approximate result used in hand calculations.
%   Regulation = (no-load - full-load)/full-load secondary voltage with the
%   primary voltage held constant.
V2 = c.d.VH;                                    % referred to the HV side
phi = acos(abs(pf)).*sign(pf);
I2 = x*c.I.*exp(-1i*phi);
s.Pout = x*c.d.S.*abs(pf);

% Exact T circuit
Em = V2 + I2*c.Z2;
I1 = I2 + Em/c.Zm;
V1 = Em + I1*c.Z1;
s.V1 = abs(V1);
s.I1 = abs(I1);
s.regulation = abs(V1*c.Zm/(c.Z1 + c.Zm))/V2 - 1;
s.Pcore   = abs(Em).^2/c.Rc;
s.Pcopper = abs(I1).^2*real(c.Z1) + abs(I2).^2*real(c.Z2);
s.Pin = real(V1.*conj(I1));
s.eff = s.Pout./s.Pin;

% Approximate circuit: shunt branch at the terminals, constant core loss
s.regulationA = abs(V2 + I2*(c.Req + 1i*c.Xeq))/V2 - 1;
s.effA = s.Pout./(s.Pout + c.d.oc.P + (x*c.I).^2*c.Req);
end
