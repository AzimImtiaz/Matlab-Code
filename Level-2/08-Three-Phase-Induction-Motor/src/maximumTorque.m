function r = maximumTorque(m, V, f, Rext)
%MAXIMUMTORQUE  Pull-out torque and slip from the Thevenin equivalent.
if nargin < 2, V = m.V; end
if nargin < 3, f = m.f; end
if nargin < 4, Rext = 0; end
k = f/m.f;
Z1 = m.R1 + 1i*k*m.X1;  Zm = 1i*k*m.Xm;
Vth = V/sqrt(3)*abs(Zm/(Z1 + Zm));
Zth = Z1*Zm/(Z1 + Zm);
X = imag(Zth) + k*m.X2;
r.s = (m.R2 + Rext)/hypot(real(Zth), X);
r.T = 1.5*Vth^2/((2*pi*f/m.p)*(real(Zth) + hypot(real(Zth), X)));
end
