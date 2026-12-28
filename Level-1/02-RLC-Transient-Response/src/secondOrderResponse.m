function [x, dx] = secondOrderResponse(alpha, omega0, xFinal, x0, dx0, t)
%SECONDORDERRESPONSE Exact solution of x'' + 2*alpha*x' + omega0^2*(x-xFinal) = 0.
%   X0 and DX0 are x(0) and x'(0). With y = x - xFinal the equation is
%   homogeneous, and the roots of s^2 + 2*alpha*s + omega0^2 = 0 decide
%   which of the three solution forms applies.
arguments
    alpha (1,1) double {mustBeNonnegative, mustBeFinite}
    omega0 (1,1) double {mustBePositive, mustBeFinite}
    xFinal (1,1) double {mustBeFinite}
    x0 (1,1) double {mustBeFinite}
    dx0 (1,1) double {mustBeFinite}
    t double {mustBeNonnegative}
end
y0 = x0 - xFinal;
switch dampingType(alpha / omega0)
    case 'overdamped'                    % y = A1*exp(s1*t) + A2*exp(s2*t)
        s1 = -alpha + sqrt(alpha^2 - omega0^2);
        s2 = -alpha - sqrt(alpha^2 - omega0^2);
        A1 = (dx0 - s2*y0) / (s1 - s2);
        A2 = y0 - A1;
        y  = A1*exp(s1*t) + A2*exp(s2*t);
        dx = A1*s1*exp(s1*t) + A2*s2*exp(s2*t);
    case 'critically damped'             % y = (B1 + B2*t)*exp(-alpha*t)
        B1 = y0;
        B2 = dx0 + alpha*y0;
        y  = (B1 + B2*t) .* exp(-alpha*t);
        dx = (B2 - alpha*(B1 + B2*t)) .* exp(-alpha*t);
    otherwise                            % y = exp(-alpha*t)*(K1*cos + K2*sin)
        wd = sqrt(omega0^2 - alpha^2);
        K1 = y0;
        K2 = (dx0 + alpha*y0) / wd;
        y  = exp(-alpha*t) .* (K1*cos(wd*t) + K2*sin(wd*t));
        dx = exp(-alpha*t) .* ((K2*wd - alpha*K1)*cos(wd*t) - (K1*wd + alpha*K2)*sin(wd*t));
end
x = y + xFinal;
end
