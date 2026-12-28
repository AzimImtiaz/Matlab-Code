function r = virtualTests(c)
%VIRTUALTESTS  Repeat both tests on the exact T circuit.
%   The parameters were found by neglecting a small part of the circuit in
%   each test. Comparing these readings with the originals measures the error
%   caused by that approximation.
Zoc = c.Z2 + c.Zm;                              % seen from LV, referred to HV
Ioc = c.d.VH/Zoc;
r.oc = struct('V', c.d.oc.V, 'I', abs(Ioc)*c.a, 'P', real(c.d.VH*conj(Ioc)));
Zsc = c.Z1 + c.Z2*c.Zm/(c.Z2 + c.Zm);
Vsc = c.d.sc.I*Zsc;                             % rated test current applied
r.sc = struct('V', abs(Vsc), 'I', c.d.sc.I, 'P', real(Vsc)*c.d.sc.I);
end
