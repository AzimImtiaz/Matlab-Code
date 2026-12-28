function r = simulateServo(p, c, s)
%SIMULATESERVO  Position servo with voltage limit and anti-windup (RK4, fixed step).
%   States: angle, speed, current, integral term [V], derivative filter [rad].
arguments
    p (1,1) struct
    c (1,1) struct
    s (1,1) struct
end
h = s.dt;  n = round(s.tEnd/h);
half = (0:2*n)*h/2;
ref = s.ref(half);  load_ = s.load(half);        % values at full and half steps
q = [p.R, p.L, p.K, p.J*s.Jscale, p.b, p.Vmax, c.Kp, c.Ki, c.Kd, c.Tf, c.Ka, s.quantum];
x = zeros(5, 1);
X = zeros(5, n+1);  U = zeros(1, n+1);
for k = 1:n+1
    j = 2*k - 1;
    [k1, U(k)] = rates(x, ref(j), load_(j), q);
    X(:, k) = x;
    if k > n, break, end
    k2 = rates(x + h/2*k1, ref(j+1), load_(j+1), q);
    k3 = rates(x + h/2*k2, ref(j+1), load_(j+1), q);
    k4 = rates(x + h*k3,   ref(j+2), load_(j+2), q);
    x = x + h/6*(k1 + 2*k2 + 2*k3 + k4);
end
r = struct('t', half(1:2:end), 'theta', X(1,:), 'w', X(2,:), 'i', X(3,:), ...
    'u', U, 'ref', ref(1:2:end), 'load', load_(1:2:end));
end

function [dx, v] = rates(x, ref, TL, q)
% q = [R L K J b Vmax Kp Ki Kd Tf Ka quantum]
y = x(1);
if q(12) > 0, y = q(12)*round(y/q(12)); end
slope = (y - x(5))/q(10);                        % filtered derivative of the output
v0 = q(7)*(ref - y) + x(4) - q(9)*slope;         % PID law
v = min(max(v0, -q(6)), q(6));
dx = [x(2)
      (q(3)*x(3) - q(5)*x(2) - TL)/q(4)
      (v - q(1)*x(3) - q(3)*x(2))/q(2)
      q(8)*(ref - y) + q(11)*(v - v0)            % integral with back-calculation
      slope];
end
