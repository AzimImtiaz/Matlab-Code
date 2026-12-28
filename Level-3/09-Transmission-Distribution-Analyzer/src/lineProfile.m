function V = lineProfile(z, y, x, Vr, Ir)
%LINEPROFILE  Line voltage at the distance X (m) from the receiving end.
g = sqrt(z*y);  Zc = sqrt(z/y);
V = sqrt(3)*abs(cosh(g*x)*Vr/sqrt(3) + Zc*sinh(g*x)*Ir);
end
