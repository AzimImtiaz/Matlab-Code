function c = pidGains(k)
%PIDGAINS  Controller struct from [Kp Ki Kd]. Tf filters the derivative.
arguments
    k (1,3) double {mustBeNonnegative, mustBeFinite}
end
c = struct('name', '', 'Kp', k(1), 'Ki', k(2), 'Kd', k(3), 'Tf', 1e-3, 'Ka', 0);
if c.Ki > 0                                     % anti-windup rate 1/sqrt(Ti*Td) or 1/Ti
    Ti = c.Kp/c.Ki;  Td = c.Kd/c.Kp;
    if Td > 0, c.Ka = 1/sqrt(Ti*Td); else, c.Ka = 1/Ti; end
end
end
