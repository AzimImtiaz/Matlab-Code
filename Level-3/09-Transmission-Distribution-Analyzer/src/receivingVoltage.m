function V = receivingVoltage(M, Vs, P, Q)
%RECEIVINGVOLTAGE  Stable receiving-end line voltage for the load P + jQ.
%   Solves |Vs| = |A Vr + B Ir| with Ir = conj(S/Vr), a quadratic in |Vr|^2.
%   NaN if the load exceeds the maximum power of the line.
a = abs(M(1,1))^2;  S = P + 1i*Q;                 % line values, three-phase power
b = 2*real(conj(M(1,1))*M(1,2).*conj(S)) - Vs^2;  c = abs(M(1,2)*S).^2;
d = b.^2 - 4*a*c;  V = NaN(size(d));  ok = d >= 0;
V(ok) = sqrt((-b(ok) + sqrt(d(ok)))/(2*a));
end
