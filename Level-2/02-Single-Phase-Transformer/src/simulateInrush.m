function r = simulateInrush(c, angleDeg, residual, tEnd)
%SIMULATEINRUSH  Switch the unloaded transformer onto the HV supply.
%   v = sqrt(2)*VH*sin(w*t + angleDeg), closed at t = 0 with the core holding
%   a residual flux [pu]. States in per unit on peak bases: primary current
%   i and core flux linkage psi.
%       (L1/w)*di/dt = v - R1*i - e          (primary KVL)
%       (1/w)*dpsi/dt = e                    (Faraday)
%       e = Rc*(i - im(psi))                 (core-loss branch)
[fluxPts, curPts] = magnetisingCurve(c);
unsat = curPts(2)/fluxPts(2);
extra = 1/c.d.satSlope - unsat;                 % added slope beyond the knee
im = @(psi) unsat*psi + extra*sign(psi).*max(abs(psi) - fluxPts(2), 0);
R1 = real(c.Z1)/c.Zbase;
L1 = imag(c.Z1)/c.Zbase;
v  = @(t) sin(c.w*t + deg2rad(angleDeg));
    function dx = f(t, x)
        e = c.Rc_pu*(x(1) - im(x(2)));
        dx = c.w*[(v(t) - R1*x(1) - e)/L1; e];
    end
% The branch L1-Rc has a time constant below 1 microsecond: a stiff problem.
opt = odeset('RelTol', 1e-6, 'AbsTol', 1e-7, 'MaxStep', 1e-4);
[r.t, x] = ode15s(@f, [0 tEnd], [im(residual); residual], opt);
r.i_pu = x(:,1);
r.flux = x(:,2);
r.v_pu = v(r.t);
r.i    = r.i_pu*sqrt(2)*c.I;                    % [A]
r.peak = max(abs(r.i));
end
