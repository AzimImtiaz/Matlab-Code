function S = scattering(M, Z0)
%SCATTERING  Scattering matrix of a two-port from its ABCD matrix (real Z0).
A = M(1,1);  B = M(1,2)/Z0;  C = M(2,1)*Z0;  D = M(2,2);
S = [A + B - C - D, 2*(A*D - B*C); 2, -A + B - C + D]/(A + B + C + D);
end
