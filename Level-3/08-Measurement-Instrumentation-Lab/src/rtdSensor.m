function y = rtdSensor(x, direction)
%RTDSENSOR  Pt100 after IEC 60751 (Callendar-Van Dusen), -200 to 850 degC.
%   R = RTDSENSOR(T) in ohm; T = RTDSENSOR(R, 'inverse') in degC.
arguments
    x double
    direction (1,:) char {mustBeMember(direction, {'forward', 'inverse'})} = 'forward'
end
A = 3.9083e-3;  B = -5.775e-7;  C = -4.183e-12;  R0 = 100;
f = @(T) R0*(1 + A*T + B*T.^2 + C*(T - 100).*T.^3.*(T < 0));
if strcmp(direction, 'forward')
    if any(x(:) < -200 | x(:) > 850), error('rtdSensor:range', 'Temperature outside -200...850 degC.'); end
    y = f(x);
else
    y = (-A + sqrt(A^2 - 4*B*(1 - x/R0)))/(2*B);          % exact above 0 degC
    for k = 1:6                                           % Newton steps for T < 0
        d = R0*(A + 2*B*y + C*(4*y.^3 - 300*y.^2).*(y < 0));
        y = y - (f(y) - x)./d;
    end
end
end
