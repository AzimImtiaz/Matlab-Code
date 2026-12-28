function r = solveMotor(m, s, V, f, Rext)
%SOLVEMOTOR  Steady state from the equivalent circuit.
%   s slip (array, not 0), V line voltage [V], f frequency [Hz],
%   Rext resistance added per rotor phase, referred to the stator [ohm].
if nargin < 3, V = m.V; end
if nargin < 4, f = m.f; end
if nargin < 5, Rext = 0; end
k = f/m.f;                                      % reactance grows with f
R2 = m.R2 + Rext;
Zr = R2./s + 1i*k*m.X2;
Zm = 1i*k*m.Xm;
Zf = Zr*Zm./(Zr + Zm);
r.I1 = V/sqrt(3)./(m.R1 + 1i*k*m.X1 + Zf);      % phasor, phase voltage at 0 deg
r.I2 = r.I1.*Zf./Zr;
r.pf = cos(angle(r.I1));
r.Pin  = 3*V/sqrt(3)*real(r.I1);
r.Pscl = 3*abs(r.I1).^2*m.R1;
r.Pag  = 3*abs(r.I2).^2*R2./s;                  % air-gap power
r.Prcl = s.*r.Pag;                              % total rotor-circuit loss
r.Pconv = (1 - s).*r.Pag;
ws = 2*pi*f/m.p;
r.w = (1 - s)*ws;                               % shaft speed [rad/s]
r.rpm = r.w*30/pi;
r.T = r.Pag/ws;                                 % developed torque [N m]
r.Pout = r.Pconv - m.Prot;                      % valid near normal speed
r.Tload = r.Pout./r.w;
r.eff = r.Pout./r.Pin;
end
