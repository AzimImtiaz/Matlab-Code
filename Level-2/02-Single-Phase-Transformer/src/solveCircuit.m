function s = solveCircuit(c, V1, ZL)
%SOLVECIRCUIT  Exact T circuit fed with V1 [V rms] on the high-voltage side.
%   ZL is the load impedance in ohms on the LOW-voltage side.
%   s has I1, Pin (HV side) and V2, I2 (actual low-voltage side values).
Zs = c.Z2 + c.a^2*ZL;
Zin = c.Z1 + 1/(1/c.Zm + 1/Zs);
I1 = V1/Zin;
I2 = (V1 - I1*c.Z1)/Zs;
s.I1  = abs(I1);
s.Pin = real(V1*conj(I1));
s.V2  = abs(I2*ZL*c.a);
s.I2  = abs(I2)*c.a;
end
