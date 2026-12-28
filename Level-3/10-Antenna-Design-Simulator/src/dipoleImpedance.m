function r = dipoleImpedance(L, a)
%DIPOLEIMPEDANCE  Impedance of a thin dipole, induced EMF method.
%   L length and A wire radius in wavelengths. r.Rm, r.Xm refer to the current
%   maximum, r.Z to the feed point. Not valid near L = 1, 2, ... where the
%   assumed current is zero at the feed.
arguments
    L double {mustBePositive}
    a (1,1) double {mustBePositive} = 1e-3
end
if any(a > L/10), error('dipoleImpedance:thick', 'The wire must be thin (radius below length/10).'); end
eta = 376.730313668;  g = 0.577215664901533;  x = 2*pi*L;
[S1, C1] = sinCosIntegral(x);  [S2, C2] = sinCosIntegral(2*x);  [~, C3] = sinCosIntegral(4*pi*a^2./L);
Ci1 = g + log(x) - C1;  Ci2 = g + log(2*x) - C2;  Ci3 = g + log(4*pi*a^2./L) - C3;
r.Rm = eta/(2*pi)*(C1 + sin(x)/2.*(S2 - 2*S1) + cos(x)/2.*(2*C1 - C2));       % logarithms cancel
r.Xm = eta/(4*pi)*(2*S1 + cos(x).*(2*S1 - S2) - sin(x).*(2*Ci1 - Ci2 - Ci3));
r.Z = (r.Rm + 1i*r.Xm)./sin(x/2).^2;
end
