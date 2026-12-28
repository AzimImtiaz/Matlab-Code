function s = doubleStub(ZL, Z0, d)
%DOUBLESTUB  Shunt double-stub tuner, first stub at the load.
%   D distance between the stubs in wavelengths. s.B1, s.B2 normalised
%   susceptances (two solutions), s.open1, s.open2 open stub lengths. The error
%   'doubleStub:forbidden' marks loads which cannot be matched.
arguments
    ZL (1,1) double
    Z0 (1,1) double {mustBePositive}
    d (1,1) double {mustBeInRange(d, 0, 0.5, 'exclusive')} = 0.125
end
y = Z0/ZL;  g = real(y);  b = imag(y);  t = tan(2*pi*d);
if g > (1 + t^2)/t^2, error('doubleStub:forbidden', 'Conductance %.2f is larger than the limit %.2f for this spacing.', g, (1 + t^2)/t^2); end
r = [1 -1]*sqrt(max((1 + t^2)*g - g^2*t^2, 0));
s.B1 = -b + (1 + r)/t;  s.B2 = (r + g)/(g*t);
len = @(B) mod(atan(B)/(2*pi), 0.5);  s.open1 = len(s.B1);  s.open2 = len(s.B2);  s.d = d;
end
