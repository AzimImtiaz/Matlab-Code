function r = simulateMotor(m, loadTorque, tSpan, V)
%SIMULATEMOTOR  Dynamic two-axis model switched onto the supply at standstill.
%   loadTorque(t, w) in N m. tSpan is an end time or a vector of times.
%   States: stator and rotor flux linkages (complex, stationary frame, peak
%   phase values) and shaft speed w.
%       d(ps)/dt = vs - R1*is
%       d(pr)/dt = -R2*ir + j*p*w*pr
%       J*dw/dt  = T - Tload,   T = 1.5*p*Im(conj(ps)*is)
if nargin < 4, V = m.V; end
if isscalar(tSpan), tSpan = [0 tSpan]; end
wb = 2*pi*m.f;
Lm = m.Xm/wb;  Ls = Lm + m.X1/wb;  Lr = Lm + m.X2/wb;
D = Ls*Lr - Lm^2;
Vp = V*sqrt(2/3);
is_ = @(ps, pr) (Lr*ps - Lm*pr)/D;
ir_ = @(ps, pr) (Ls*pr - Lm*ps)/D;
torque = @(ps, pr) 1.5*m.p*imag(conj(ps).*is_(ps, pr));
    function dx = f(t, x)
        ps = x(1) + 1i*x(2);  pr = x(3) + 1i*x(4);  w = x(5);
        dps = -1i*Vp*exp(1i*wb*t) - m.R1*is_(ps, pr);     % va = Vp*sin(wb*t)
        dpr = -m.R2*ir_(ps, pr) + 1i*m.p*w*pr;
        dx = [real(dps); imag(dps); real(dpr); imag(dpr); ...
              (torque(ps, pr) - loadTorque(t, w))/m.J];
    end
[r.t, x] = ode45(@f, tSpan, zeros(5, 1), odeset('RelTol', 1e-7, 'AbsTol', 1e-7));
ps = x(:,1) + 1i*x(:,2);  pr = x(:,3) + 1i*x(:,4);
r.w = x(:,5);
r.T = torque(ps, pr);
r.is = is_(ps, pr);                             % space vector, magnitude = peak
r.ia = real(r.is);
ir = ir_(ps, pr);
r.pin = 1.5*real(-1i*Vp*exp(1i*wb*r.t).*conj(r.is));     % electrical input [W]
r.lossStator = 1.5*m.R1*abs(r.is).^2;
r.lossRotor  = 1.5*m.R2*abs(ir).^2;
r.Wfield = 0.75*real(conj(ps).*r.is + conj(pr).*ir);    % magnetic energy [J]
end
