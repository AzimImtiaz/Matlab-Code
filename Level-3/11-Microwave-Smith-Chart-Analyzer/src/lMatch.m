function s = lMatch(ZL, Z0)
%LMATCH  Both L-sections that match ZL to Z0 (one shunt, one series element).
%   s.X series reactance, s.B shunt susceptance. s.order: 'shunt at load' if
%   R_L > Z0, otherwise 'series at load'.
R = real(ZL);  X = imag(ZL);  k = [1 -1];
if R <= 0, error('lMatch:load', 'The load must have a positive resistance.'); end
if R > Z0
    s.B = (X + k*sqrt(R/Z0)*sqrt(R^2 + X^2 - Z0*R))/(R^2 + X^2);  s.X = 1./s.B + X*Z0/R - Z0./(s.B*R);  s.order = 'shunt at load';
else
    s.X = k*sqrt(R*(Z0 - R)) - X;  s.B = k*sqrt((Z0 - R)/R)/Z0;  s.order = 'series at load';
end
end
