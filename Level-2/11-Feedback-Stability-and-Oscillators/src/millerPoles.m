function [fp, fz] = millerPoles(a, Cf)
%MILLERPOLES  Poles and zero [Hz] of the second stage with feedback capacitor Cf.
%   Node equations of the stage give
%   1 + s*(R1*(C1+Cf) + R2*(C2+Cf) + gm*R1*R2*Cf) + s^2*R1*R2*(C1*C2 + Cf*(C1+C2))
b = a.R1*(a.C1 + Cf) + a.R2*(a.C2 + Cf) + a.gm*a.R1*a.R2*Cf;
c = a.R1*a.R2*(a.C1*a.C2 + Cf*(a.C1 + a.C2));
big = (b + sqrt(b^2 - 4*c))/2;                  % the two poles are real
fp = [1/big, big/c]/(2*pi);
fz = -a.gm/(2*pi*Cf);                           % right half plane
end
