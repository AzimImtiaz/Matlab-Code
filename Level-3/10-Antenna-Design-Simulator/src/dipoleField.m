function F = dipoleField(theta, L)
%DIPOLEFIELD  Field pattern of a centre-fed thin dipole of L wavelengths.
%   THETA in rad from the wire axis. Sinusoidal current, unit maximum:
%   E = 60 |I| |F| / r. F may be negative (phase of the lobe).
arguments
    theta double
    L (1,1) double {mustBePositive}
end
s = sin(theta);  F = zeros(size(theta));  ok = abs(s) > 1e-9;
F(ok) = (cos(pi*L*cos(theta(ok))) - cos(pi*L))./s(ok);
end
