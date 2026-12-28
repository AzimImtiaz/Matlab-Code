function Z = inputImpedance(ZL, Z0, gl)
%INPUTIMPEDANCE  Impedance seen through a line with complex GL = gamma*length.
%   For a lossless line of d wavelengths use GL = 2j*pi*d. ZL may be 0 or Inf.
s = sinh(gl);  c = cosh(gl);
if isscalar(ZL), ZL = ZL*ones(size(gl)); end
n = ZL.*c + Z0.*s;  d = Z0.*c + ZL.*s;  o = isinf(ZL);  c = c.*ones(size(n));  s = s.*ones(size(n));
n(o) = c(o);  d(o) = s(o);  Z = Z0.*n./d;
end
