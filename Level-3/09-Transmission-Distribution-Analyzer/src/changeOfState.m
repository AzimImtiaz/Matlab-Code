function H2 = changeOfState(c, span, H1, w1, T1, w2, T2)
%CHANGEOFSTATE  Horizontal tension after a change of temperature and load.
%   Parabolic state equation: elastic and thermal elongation of a level span.
%   H^3 + H^2 (E A alpha dT + E A w1^2 L^2/(24 H1^2) - H1) = E A w2^2 L^2/24
K = c.E*c.area;
b = K*c.alpha*(T2 - T1) + K*(w1*span)^2/(24*H1^2) - H1;
r = roots([1, b, 0, -K*(w2*span)^2/24]);
H2 = real(r(abs(imag(r)) < 1e-6*abs(r) & real(r) > 0));
end
